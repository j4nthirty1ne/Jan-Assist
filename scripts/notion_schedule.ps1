param(
    [string]$Date = (Get-Date -Format 'yyyy-MM-dd')
)

$ErrorActionPreference = 'Stop'

$workspaceDir = Split-Path -Parent $PSScriptRoot
$openclawDir = Split-Path -Parent $workspaceDir

$calendarDataSourceId = if ($env:NOTION_CALENDAR_DATA_SOURCE_ID) {
    $env:NOTION_CALENDAR_DATA_SOURCE_ID.Trim()
} else {
    '2829c016-996a-81db-a41c-000b308772b0'
}

$tasksDataSourceId = if ($env:NOTION_TASKS_DATA_SOURCE_ID) {
    $env:NOTION_TASKS_DATA_SOURCE_ID.Trim()
} else {
    '2ab9c016-996a-8192-bb31-000b223d2484'
}

function Get-NotionToken {
    if ($env:NOTION_API_KEY) {
        return $env:NOTION_API_KEY.Trim()
    }

    $homeTokenPath = Join-Path $HOME '.config\notion\api_key'
    if (Test-Path $homeTokenPath) {
        return (Get-Content $homeTokenPath -Raw).Trim()
    }

    $envFiles = @(
        (Join-Path $workspaceDir '.env'),
        (Join-Path $openclawDir '.env')
    )

    foreach ($envFile in $envFiles) {
        if (Test-Path $envFile) {
            $line = Get-Content $envFile | Where-Object { $_ -match '^NOTION_API_KEY=' } | Select-Object -First 1
            if ($line) {
                return $line.Substring('NOTION_API_KEY='.Length).Trim()
            }
        }
    }

    throw 'NOTION_API_KEY not found in env, ~/.config/notion/api_key, workspace/.env, or ../.env'
}

function Invoke-NotionJson {
    param(
        [string]$Method,
        [string]$Uri,
        [object]$Body = $null
    )

    $token = Get-NotionToken
    $headers = @{
        Authorization    = "Bearer $token"
        'Notion-Version' = '2025-09-03'
        'Content-Type'   = 'application/json'
    }

    if ($null -eq $Body) {
        return Invoke-RestMethod -Method $Method -Uri $Uri -Headers $headers
    }

    return Invoke-RestMethod -Method $Method -Uri $Uri -Headers $headers -Body ($Body | ConvertTo-Json -Depth 10)
}

function Join-PlainText {
    param([object[]]$RichText)

    if (-not $RichText) {
        return ''
    }

    return ($RichText | ForEach-Object { $_.plain_text }) -join ''
}

$calendarQuery = @{
    filter = @{
        property = 'Date'
        date     = @{
            equals = $Date
        }
    }
}

$taskQuery = @{
    filter = @{
        property = 'Due date'
        date     = @{
            equals = $Date
        }
    }
}

$calendarResponse = Invoke-NotionJson -Method Post -Uri "https://api.notion.com/v1/data_sources/$calendarDataSourceId/query" -Body $calendarQuery
$taskResponse = Invoke-NotionJson -Method Post -Uri "https://api.notion.com/v1/data_sources/$tasksDataSourceId/query" -Body $taskQuery

$events = @(
    $calendarResponse.results | ForEach-Object {
        [pscustomobject]@{
            name  = Join-PlainText $_.properties.Name.title
            date  = $_.properties.Date.date.start
            place = if ($_.properties.Place.place.name) { $_.properties.Place.place.name } else { '' }
            tags  = @($_.properties.Tags.multi_select | ForEach-Object { $_.name })
            url   = $_.url
        }
    }
)

$tasks = @(
    $taskResponse.results | ForEach-Object {
        [pscustomobject]@{
            task   = Join-PlainText $_.properties.'Task name'.title
            due    = $_.properties.'Due date'.date.start
            status = $_.properties.Status.status.name
            url    = $_.url
        }
    }
)

[pscustomobject]@{
    date   = $Date
    source = 'Notion:SCHEDULE AND TASK'
    events = $events
    tasks  = $tasks
} | ConvertTo-Json -Depth 8
