# Resolves where Cargo puts build output for a project. CARGO_TARGET_DIR or build.target-dir in .cargo\config.toml
# can move it away from the default target\ folder; payload.txt and the scripts must follow it.
function Get-TargetDir([string]$ProjectDir) {
    Push-Location $ProjectDir
    try {
        $raw = & cargo metadata --format-version 1 --no-deps
        if ($LASTEXITCODE -or -not $raw) { throw "cargo metadata failed in $ProjectDir" }
        $meta = ((@($raw) -join [Environment]::NewLine) | ConvertFrom-Json)
        return [IO.Path]::GetFullPath([string]$meta.target_directory)
    } finally { Pop-Location }
}
