# iOS Kernelcache Comparison

This report compares the byte sizes and SHA-256 digests of 28 `kernelcache.release.*` files extracted from remote IPSWs. The range runs from iOS 27.1 through iOS 27.3 beta 1 and includes public releases, betas, and release candidates. AppleDB lists the first 27.3 beta as `27.3 beta`, build `24C5037i`.

| Model | Product identifier | Files |
| --- | --- | ---: |
| iPhone 17 Pro Max | `iPhone18,2` | 8 |
| iPhone 18 Pro Max (US) | `iPhone19,3` | 8 |
| iPhone 18 Pro Max (Global) | `iPhone19,7` | 8 |
| iPhone Duo | `iPhone19,4` | 4 |

The sample uses this [AppleDB snapshot](https://github.com/littlebyteorg/appledb/commit/a25e59c7c653e5048648adf814ca5edef9b37587). AppleDB has no sources for iPhone Duo builds `24A94229` and `24A94232`, and lists only OTA sources for `24B91016`. The report omits those three builds.

## Results

One of the 378 unordered pairs has the same size and SHA-256 digest. It is the iPhone Duo and iPhone 18 Pro Max (Global) pair on iOS 27.3 beta 1, build `24C5037i`. Another 17 pairs have the same size and different digests. The remaining 360 differ in both size and digest.

- [coverage.csv](coverage.csv) lists the build and model combinations in the sample.
- [manifest.csv](manifest.csv) records the size in bytes and SHA-256 digest of each complete extracted file.
- [pairs.csv](pairs.csv) lists each unordered pair once. Each side is identified by its build and model. The `delta_bytes` column subtracts the left size from the right size. The `same_size` and `same_sha256` columns give the corresponding equality checks.

## Reproduce the report

Install PowerShell and [ipsw](https://github.com/blacktop/ipsw), then run the following commands from the repository root.

```powershell
$root = Join-Path (Get-Location) 'firmware'
foreach ($row in (Import-Csv .\coverage.csv)) {
    $out = Join-Path $root "$($row.build)/$($row.device)"
    ipsw download appledb --os iOS --type ipsw --build $row.build `
        --device $row.device --kernel --confirm --output $out
    if ($LASTEXITCODE -ne 0) {
        throw "Extraction failed for $($row.build) $($row.device)"
    }
}
.\Compare-Kernelcache.ps1 -InputRoot $root
```

The script expects one nonempty `kernelcache.release.<product identifier>` file per coverage row and regenerates the two comparison reports. Git ignores the local `firmware/` directory. Reproduction depends on the current AppleDB records and availability of the linked IPSWs.
