$ErrorActionPreference = "Stop"

$Root = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$Bundler = Join-Path $Root "Build\Bundler\bundle.py"
$WorkerDir = Join-Path $Root "Worker"

Write-Host "[glass-ui] Rebuilding Dist/ and Worker/src/lib_bundle.js..."
python $Bundler
if ($LASTEXITCODE -ne 0) {
	exit $LASTEXITCODE
}

$cfCmd = Get-Command cf -ErrorAction SilentlyContinue
if (-not $cfCmd) {
	Write-Warning "Cloudflare CLI ('cf') is not installed."
	Write-Host "Install & sign in once:"
	Write-Host "  npm install -g cf"
	Write-Host "  cf auth login"
	exit 1
}

Push-Location $WorkerDir
try {
	Write-Host "[glass-ui] Deploying Worker to Cloudflare..."
	cf deploy
} finally {
	Pop-Location
}
