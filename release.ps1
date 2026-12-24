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

function Invoke-PreflightCheck {
    Write-Host '[Pre-flight] Memeriksa versi, format, analisis, dan test...' -ForegroundColor Cyan
    node --test scripts/release.test.mjs
    if ($LASTEXITCODE -ne 0) { throw 'Test versi rilis gagal.' }
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get gagal.' }
    dart format --output=none --set-exit-if-changed lib test integration_test
    if ($LASTEXITCODE -ne 0) { throw 'Periksa format kode Dart.' }
    flutter analyze --fatal-infos --fatal-warnings
    if ($LASTEXITCODE -ne 0) { throw 'flutter analyze gagal.' }
    flutter test
    if ($LASTEXITCODE -ne 0) { throw 'flutter test gagal.' }
    Write-Host '[Pre-flight] Semua pemeriksaan lulus.' -ForegroundColor Green
}

function Invoke-OptionalCommit {
    $changes = Invoke-SuarGit status --short
    if (!$changes) { return }
    $changes | Out-Host
    $message = Read-Host 'Pesan commit untuk semua perubahan (Enter untuk push commit yang sudah ada saja)'
    if (![string]::IsNullOrWhiteSpace($message)) {
        Invoke-SuarGit add --all
        Invoke-SuarGit commit -m $message
    }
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

    $interactive = !$DryRun -and !$Yes -and !$PSBoundParameters.ContainsKey('Bump')
    if ($interactive) {
        Write-Host '=== SUAR RELEASE & CI/CD LAUNCHER ===' -ForegroundColor Cyan
        Write-Host '[1] Verifikasi lokal + push branch untuk CI'
        Write-Host '[2] Verifikasi lokal + build APK release lokal (tanpa push)'
        Write-Host '[3] Verifikasi lokal + rilis APK melalui GitHub Actions'
        switch ((Read-Host 'Pilih aksi (1/2/3)').Trim()) {
            '1' {
                $branch = Invoke-SuarGit branch --show-current
                if (!$branch) { throw 'Pilih branch sebelum push.' }
                Invoke-PreflightCheck
                Invoke-OptionalCommit
                Invoke-SuarGit push -u origin "HEAD:refs/heads/$branch"
                Write-Host "Branch $branch terkirim. Pantau CI di GitHub Actions."
                return
            }
            '2' {
                Invoke-PreflightCheck
                flutter build apk --release --target-platform android-arm64
                if ($LASTEXITCODE -ne 0) { throw 'Build APK release gagal.' }
                Write-Host 'APK lokal (debug key): build/app/outputs/flutter-apk/app-release.apk'
                return
            }
            '3' {
                Get-Content pubspec.yaml | Select-String '^version:' | Out-Host
                $choice = (Read-Host 'Kenaikan versi (major/minor/patch, Enter = patch)').Trim()
                if ($choice) { $Bump = $choice }
            }
            default { throw 'Pilihan tidak valid.' }
        }
    }

    if ((Invoke-SuarGit branch --show-current) -ne 'main') {
        throw 'Jalankan rilis dari branch main.'
    }

    if (!$DryRun) {
        Invoke-PreflightCheck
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
    if (($interactive -or $changes) -and !$Yes -and (Read-Host 'Sertakan semua perubahan dan rilis? [y/N]') -ne 'y') {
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
    }
    catch {
        Write-Warning "Commit dan tag lokal tetap ada. Setelah mengatasi penyebabnya, ulangi git push --atomic origin HEAD:refs/heads/main refs/tags/$tag"
        throw
    }
    Write-Host "Tag $tag terkirim. Pantau pengujian dan build APK di GitHub Actions."
    Write-Host 'https://github.com/aandrsta/suar/actions/workflows/release.yml'
}
finally {
    Pop-Location
}
