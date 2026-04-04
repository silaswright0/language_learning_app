param(
    [string]$Device = ""
)

$configPath = Join-Path $PSScriptRoot "..\\.vscode\\supabase.local.json"
$config = Get-Content $configPath | ConvertFrom-Json

$arguments = @(
    "run"
    "--dart-define=SUPABASE_URL=$($config.supabaseUrl)"
    "--dart-define=SUPABASE_ANON_KEY=$($config.supabaseAnonKey)"
)

if (-not [string]::IsNullOrWhiteSpace($Device)) {
    $arguments += @("-d", $Device)
}

& flutter @arguments
