$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifestPath = Join-Path $repoRoot "MANIFEST.json"
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$outputPath = Join-Path $repoRoot $manifest.rebuild_filename

if (Test-Path -LiteralPath $outputPath) {
    Remove-Item -LiteralPath $outputPath -Force
}

$stream = [System.IO.File]::Create($outputPath)
try {
    foreach ($part in $manifest.parts) {
        $relativePath = $part.path -replace "/", [System.IO.Path]::DirectorySeparatorChar
        $partPath = Join-Path $repoRoot $relativePath

        if (-not (Test-Path -LiteralPath $partPath)) {
            throw "Missing part: $partPath"
        }

        $actualSize = (Get-Item -LiteralPath $partPath).Length
        if ([int64]$actualSize -ne [int64]$part.size) {
            throw "Size mismatch for $($part.path): expected $($part.size), got $actualSize"
        }

        $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $partPath).Hash.ToLowerInvariant()
        if ($actualHash -ne $part.sha256) {
            throw "SHA256 mismatch for $($part.path): expected $($part.sha256), got $actualHash"
        }

        $partStream = [System.IO.File]::OpenRead($partPath)
        try {
            $partStream.CopyTo($stream)
        } finally {
            $partStream.Dispose()
        }
    }
} finally {
    $stream.Dispose()
}

$rebuiltHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $outputPath).Hash.ToLowerInvariant()
if ($rebuiltHash -ne $manifest.original_sha256) {
    throw "Rebuilt SHA256 mismatch: expected $($manifest.original_sha256), got $rebuiltHash"
}

Write-Host "Rebuilt: $outputPath"
Write-Host "SHA256 : $rebuiltHash"
Write-Host "Checksum OK"
