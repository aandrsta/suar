# Run with pwsh ./release.ps1 or .\release.ps1 in Windows PowerShell.
[CmdletBinding()]
param(
    [ValidateSet('patch', 'minor', 'major')]
    [string]$Bump = 'patch',
    [switch]$SetupSigning,
    [switch]$UploadSigning,
    [switch]$DryRun,
    [switch]$Yes
)

$ErrorActionPreference = 'Stop'
function Invoke-SuarGit {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw "Git gagal: git $args" }
}

Push-Location -LiteralPath $PSScriptRoot
try {
    if ($SetupSigning -or $UploadSigning) {
        if ($DryRun -or ($SetupSigning -and $UploadSigning)) {
            throw 'Pilih satu mode saja: -SetupSigning, -UploadSigning, atau -DryRun.'
        }
        & ./scripts/setup-signing.ps1 -UploadExisting:$UploadSigning
        return
    }

    if ((Invoke-SuarGit branch --show-current) -ne 'main') {
        throw 'Jalankan rilis dari branch main.'
    }

    if (!$DryRun) {
        Invoke-SuarGit fetch origin main --tags
        Invoke-SuarGit merge-base --is-ancestor FETCH_HEAD HEAD
    }

    $plan = & node scripts/release.mjs --plan $Bump.ToLowerInvariant()
    if ($LASTEXITCODE -ne 0) { throw 'Gagal menentukan versi rilis.' }
    $release = $plan | ConvertFrom-Json
    $tag = $release.tag
    $version = $tag.Substring(1) + '+' + $release.build
    Write-Host "Suar $version -> origin/main dan $tag" -ForegroundColor Cyan
    $changes = Invoke-SuarGit status --short
    if ($changes) {
        Write-Host 'Perubahan yang akan ikut dalam commit rilis:'
        $changes | Out-Host
    }
    if ($DryRun) {
        Write-Host 'Pratinjau memakai tag lokal. Tidak ada perubahan atau push.'
        return
    }
    if ($changes -and !$Yes -and (Read-Host 'Sertakan semua perubahan dan rilis? [y/N]') -ne 'y') {
        Write-Host 'Rilis dibatalkan.'
        return
    }

    $path = Join-Path $PSScriptRoot 'pubspec.yaml'
    $spec = [IO.File]::ReadAllText($path)
    $updated = $spec -replace '(?m)^version:[ \t]+[^\s#]+', "version: $version"
    [IO.File]::WriteAllText($path, $updated, [Text.UTF8Encoding]::new($false))
    Invoke-SuarGit add --all
    if (Invoke-SuarGit diff --cached --name-only) {
        Invoke-SuarGit commit -m "chore: release Suar $tag"
    }
    Invoke-SuarGit tag -a $tag -m "Suar $tag"
    try {
        Invoke-SuarGit push --atomic origin HEAD:refs/heads/main "refs/tags/$tag"
    } catch {
        Write-Warning "Commit dan tag lokal tetap ada. Setelah mengatasi penyebabnya, ulangi git push --atomic origin HEAD:refs/heads/main refs/tags/$tag"
        throw
    }
    Write-Host "Tag $tag terkirim. Pantau pengujian dan build APK di GitHub Actions."
    Write-Host 'https://github.com/aandrsta/suar/actions/workflows/release.yml'
} finally {
    Pop-Location
}
