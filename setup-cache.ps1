# Pre-popule le cache winCodeSign pour electron-builder
# Contourne l'erreur "Cannot create symbolic link" sur Windows sans Developer Mode

$cacheDir = "$env:LOCALAPPDATA\electron-builder\Cache\winCodeSign"
$targetDir = "$cacheDir\winCodeSign-2.6.0"
$zipPath   = "$cacheDir\winCodeSign-2.6.0.7z"
$sevenZip  = "C:\shiftnet-electron\node_modules\7zip-bin\win\x64\7za.exe"
$url       = "https://github.com/electron-userland/electron-builder-binaries/releases/download/winCodeSign-2.6.0/winCodeSign-2.6.0.7z"

# Nettoyer les tentatives précédentes ratées (dossiers temp numériques)
Get-ChildItem $cacheDir -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match '^\d+$' } |
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

if (Test-Path $targetDir) {
    Write-Host "Cache déjà présent : $targetDir"
} else {
    New-Item -ItemType Directory -Force $targetDir | Out-Null

    if (-not (Test-Path $zipPath)) {
        Write-Host "Téléchargement winCodeSign-2.6.0.7z..."
        Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing
    }

    Write-Host "Extraction (les 2 erreurs de symlinks macOS sont ignorées)..."
    # exit code 2 = warnings only — les fichiers Windows sont quand même extraits
    & $sevenZip x -bd -y $zipPath "-o$targetDir"

    # Créer des fichiers vides à la place des symlinks macOS manquants
    $missing = @(
        "darwin\10.12\lib\libcrypto.dylib",
        "darwin\10.12\lib\libssl.dylib"
    )
    foreach ($f in $missing) {
        $p = Join-Path $targetDir $f
        if (-not (Test-Path $p)) {
            New-Item -ItemType Directory -Force (Split-Path $p) | Out-Null
            New-Item -ItemType File -Path $p | Out-Null
            Write-Host "  Placeholder créé : $f"
        }
    }
    Write-Host "✅ Cache winCodeSign-2.6.0 prêt."
}
