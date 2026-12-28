param(
  [ValidateSet('up','stop','status','health','restart','token','check','build')]
  [string]$Action='status',
  [ValidateSet('team','self','leader','dept','admin')]
  [string]$Role='team'
)
$ErrorActionPreference='Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    if ($Action -eq 'build') {
        $maven=(Get-Command mvn.cmd -ErrorAction SilentlyContinue).Source
        if (!$maven) { $maven='D:\java_idea\IntelliJ IDEA 2024.1.7\plugins\maven\lib\maven3\bin\mvn.cmd' }
        if (!$env:JAVA_HOME -and (Test-Path 'D:\javajdk')) { $env:JAVA_HOME='D:\javajdk' }
        foreach ($project in @('services/personnel','gateway','services/performance')) {
            if (!(Test-Path "$project/pom.xml")) {continue}
            & $maven -B -ntp -f "$project/pom.xml" -DskipTests package
            if ($LASTEXITCODE) {throw "Build failed: $project"}
            if ($project -eq 'services/performance') {
                New-Item -ItemType Directory -Force deploy/target | Out-Null
                Copy-Item "$project/target/performance-*.jar" deploy/target/performance.jar
            }
        }
        if (!(Test-Path frontend/node_modules)) {
            npm.cmd --prefix frontend ci
            if ($LASTEXITCODE) {throw 'npm ci failed'}
        }
        npm.cmd --prefix frontend run build
        if ($LASTEXITCODE) {throw 'frontend build failed'}
        return
    }
    if ($Action -eq 'up' -and !(Test-Path .env)) {
        throw 'No .env. Run deploy/New-CabinEnv.ps1 for a new database only.'
    }
    if ($Action -eq 'token') {
        $prefix='DEMO_'+$Role.ToUpperInvariant()+'='
        $line=Get-Content .env | Where-Object { $_.StartsWith($prefix) }
        if (!$line) {throw 'Demo token missing'}
        Set-Clipboard -Value $line.Substring($prefix.Length)
        Write-Host "Local demo token copied for $Role. Paste into http://127.0.0.1/ and clear your clipboard afterwards."
        return
    }
    if ($Action -eq 'check') {
        node deploy/check.mjs
        if ($LASTEXITCODE) {throw 'Deployment check failed'}
        return
    }
    & wsl.exe -d CabinCompose -u root --exec sh deploy/cabin.sh $Action
    if ($LASTEXITCODE) {throw "Compose action failed: $Action"}
} finally { Pop-Location }
