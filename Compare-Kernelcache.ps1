param(
    [Parameter(Mandatory)]
    [string]$InputRoot,
    [string]$OutputRoot = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$models = @{
    'iPhone18,2' = 'iPhone 17 Pro Max'
    'iPhone19,3' = 'iPhone 18 Pro Max (US)'
    'iPhone19,7' = 'iPhone 18 Pro Max (Global)'
    'iPhone19,4' = 'iPhone Duo'
}

$manifest = @(Import-Csv (Join-Path $PSScriptRoot 'coverage.csv') |
    Sort-Object build, device | ForEach-Object {
        $entry = $_
        $modelFolder = Join-Path $InputRoot "$($entry.build)/$($entry.device)"
        $files = @(Get-ChildItem -LiteralPath $modelFolder -Recurse -File -Filter "kernelcache.release.$($entry.device)")
        if ($files.Count -ne 1 -or $files[0].Length -eq 0) {
            throw "Expected one nonempty kernelcache in $modelFolder"
        }
        $file = $files[0]
        [pscustomobject]@{
            build = $entry.build
            version = $entry.version
            device = $entry.device
            model = $models[$entry.device]
            bytes = $file.Length
            sha256 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        }
    })

$pairs = for ($i = 0; $i -lt $manifest.Count; $i++) {
    for ($j = $i + 1; $j -lt $manifest.Count; $j++) {
        $left = $manifest[$i]
        $right = $manifest[$j]
        [pscustomobject]@{
            left_build = $left.build
            left_version = $left.version
            left_device = $left.device
            left_model = $left.model
            left_bytes = $left.bytes
            left_sha256 = $left.sha256
            right_build = $right.build
            right_version = $right.version
            right_device = $right.device
            right_model = $right.model
            right_bytes = $right.bytes
            right_sha256 = $right.sha256
            delta_bytes = $right.bytes - $left.bytes
            same_size = $left.bytes -eq $right.bytes
            same_sha256 = $left.sha256 -eq $right.sha256
        }
    }
}

New-Item -ItemType Directory -Force -Path $OutputRoot | Out-Null
$manifest | Export-Csv (Join-Path $OutputRoot 'manifest.csv') -NoTypeInformation
$pairs | Export-Csv (Join-Path $OutputRoot 'pairs.csv') -NoTypeInformation
