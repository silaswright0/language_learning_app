param(
    [string]$Device = ""
)

$configPath = Join-Path $PSScriptRoot "..\\.vscode\\supabase.local.json"

if (-not (Test-Path $configPath)) {
    Write-Error "Missing $configPath. Create it and add supabaseUrl and supabaseAnonKey."
    exit 1
}

$config = Get-Content $configPath | ConvertFrom-Json

if ([string]::IsNullOrWhiteSpace($config.supabaseUrl) -or $config.supabaseUrl -like "PASTE_*") {
    Write-Error "Set supabaseUrl in .vscode/supabase.local.json"
    exit 1
}

if ([string]::IsNullOrWhiteSpace($config.supabaseAnonKey) -or $config.supabaseAnonKey -like "PASTE_*") {
    Write-Error "Set supabaseAnonKey in .vscode/supabase.local.json"
    exit 1
}

$arguments = @(
    "run"
    "--dart-define=SUPABASE_URL=$($config.supabaseUrl)"
    "--dart-define=SUPABASE_ANON_KEY=$($config.supabaseAnonKey)"
)

if (-not [string]::IsNullOrWhiteSpace($Device)) {
    $arguments += @("-d", $Device)
}

& flutter @arguments
