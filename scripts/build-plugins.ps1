# Builds every plugin and copies the exes listed in payload.txt into payload\. No admin needed.
#   powershell -ExecutionPolicy Bypass -File scripts\build-plugins.ps1
# cargo only rebuilds what changed, so this is also the fast path after editing one plugin.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
. "$PSScriptRoot\target-dir.ps1"
function Build([string]$dir, [string[]]$a) {
    Push-Location $dir
    try { cargo build --release @a; if ($LASTEXITCODE) { throw "cargo build failed in $dir" } } finally { Pop-Location }
}
Build $root '--workspace', '--exclude', 'plugin-launcher' # the launcher embeds payload\, so it is built after the copy
Build "$root\plugins\rust-search" @()                     # outside the workspace (needs panic = unwind, see Cargo.toml)
$wsTarget = Get-TargetDir $root
$rsTarget = Get-TargetDir "$root\plugins\rust-search"
New-Item -ItemType Directory -Force "$root\payload" | Out-Null
foreach ($l in Get-Content "$root\payload.txt") {
    if ($l -match '^\s*(#|$)') { continue }
    $name, $src = $l -split '=', 2
    $src = $src.Trim()
    # payload.txt uses the default target layout; CARGO_TARGET_DIR or build.target-dir can move the output
    if ($src.StartsWith('plugins/rust-search/target/', [StringComparison]::OrdinalIgnoreCase)) {
        $from = Join-Path $rsTarget $src.Substring('plugins/rust-search/target/'.Length)
    } elseif ($src.StartsWith('target/', [StringComparison]::OrdinalIgnoreCase)) {
        $from = Join-Path $wsTarget $src.Substring('target/'.Length)
    } else {
        throw "payload.txt: unexpected source path: $src"
    }
    Copy-Item $from (Join-Path "$root\payload" $name.Trim()) -Force
}
Write-Host "payload\ refreshed"
