$ErrorActionPreference = 'Stop'
$path = Join-Path $PSScriptRoot '../.env'
if (Test-Path -LiteralPath $path) { throw 'Existing .env kept. Do not replace credentials for an initialized volume.' }
$keys = @('MYSQL_ROOT_PASSWORD','PERSONNEL_DB_PASSWORD','PERSONNEL_MIGRATION_PASSWORD',
    'PERFORMANCE_DB_PASSWORD','PERFORMANCE_MIGRATION_PASSWORD','PERFORMANCE_OPERATOR_PASSWORD',
    'CABIN_TOKEN_PERSONNEL','CABIN_TOKEN_PERFORMANCE','CABIN_TOKEN_EVENT','CABIN_TOKEN_WORKFLOW',
    'DEMO_TEAM','DEMO_LEADER','DEMO_ADMIN','DEMO_DEPT','DEMO_SELF')
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $lines = foreach ($name in $keys) {
        $bytes = New-Object byte[] 32
        $rng.GetBytes($bytes)
        $name + '=' + [BitConverter]::ToString($bytes).Replace('-','').ToLowerInvariant()
    }
    [IO.File]::WriteAllLines($path,[string[]]$lines,[Text.Encoding]::ASCII)
} finally { $rng.Dispose() }
