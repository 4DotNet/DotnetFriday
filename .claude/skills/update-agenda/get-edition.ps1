<#
.SYNOPSIS
    Fetches one DotnetFriday edition from Sessionize and prints it as JSON, ready to map onto config.yaml.

.DESCRIPTION
    Joins the GridSmart agenda with the Speakers list, drops service sessions (breaks, dinner),
    and converts the UTC start/end times to Dutch local time (Europe/Amsterdam).
    Without -Date it lists all edition dates so the caller can pick one.

.EXAMPLE
    pwsh -File get-edition.ps1 -Date 2026-11-27
    pwsh -File get-edition.ps1
#>
param(
    [string] $Date
)

$ErrorActionPreference = 'Stop'

$agendaUrl = 'https://sessionize.com/api/v2/l1ueluvh/view/GridSmart'
$speakersUrl = 'https://sessionize.com/api/v2/l1ueluvh/view/Speakers'

function ConvertTo-Utc($value) {
    # ConvertFrom-Json may already have turned the ISO string into a DateTime; normalise to UTC either way.
    if ($value -is [datetime]) {
        switch ($value.Kind) {
            'Utc' { return $value }
            'Local' { return $value.ToUniversalTime() }
            default { return [datetime]::SpecifyKind($value, 'Utc') }
        }
    }
    return [datetimeoffset]::Parse([string]$value, [cultureinfo]::InvariantCulture).UtcDateTime
}

try { $zone = [TimeZoneInfo]::FindSystemTimeZoneById('Europe/Amsterdam') }
catch { $zone = [TimeZoneInfo]::FindSystemTimeZoneById('W. Europe Standard Time') }

$agenda = Invoke-RestMethod $agendaUrl

if (-not $Date) {
    $agenda | ForEach-Object { (ConvertTo-Utc $_.date).ToString('yyyy-MM-dd') }
    exit 0
}

$wanted = [datetime]::ParseExact($Date, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture)
$day = $agenda | Where-Object { (ConvertTo-Utc $_.date).Date -eq $wanted.Date } | Select-Object -First 1
if (-not $day) {
    $available = ($agenda | ForEach-Object { (ConvertTo-Utc $_.date).ToString('yyyy-MM-dd') }) -join ', '
    Write-Error "No DotnetFriday edition on $Date in Sessionize. Available dates: $available"
}

$speakers = @{}
foreach ($s in (Invoke-RestMethod $speakersUrl)) { $speakers[$s.id] = $s }

$sessions = foreach ($room in $day.rooms) {
    foreach ($session in $room.sessions) {
        if ($session.isServiceSession) { continue }
        $start = [TimeZoneInfo]::ConvertTimeFromUtc((ConvertTo-Utc $session.startsAt), $zone)
        $end = [TimeZoneInfo]::ConvertTimeFromUtc((ConvertTo-Utc $session.endsAt), $zone)
        [pscustomobject]@{
            start       = $start
            schedule    = '{0:HH:mm} - {1:HH:mm}' -f $start, $end
            title       = $session.title
            description = ($session.description -replace "`r`n", "`n")
            status      = $session.status
            speakers    = @(foreach ($ref in $session.speakers) {
                $sp = $speakers[$ref.id]
                [pscustomobject]@{
                    fullName = if ($sp) { $sp.fullName } else { $ref.name }
                    tagLine  = $sp.tagLine
                    bio      = if ($sp.bio) { $sp.bio -replace "`r`n", "`n" } else { $null }
                }
            })
        }
    }
}

[pscustomobject]@{
    date     = $wanted.ToString('yyyy-MM-dd')
    sessions = @($sessions | Sort-Object start | Select-Object schedule, title, description, status, speakers)
} | ConvertTo-Json -Depth 5
