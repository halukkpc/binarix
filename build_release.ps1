# Binarix release build - obfuscated
# Symbols are saved to build/symbols/ for crash deobfuscation

$symbolsDir = "build\symbols"
New-Item -ItemType Directory -Force -Path $symbolsDir | Out-Null

flutter build appbundle --release --obfuscate --split-debug-info=$symbolsDir

Write-Host ""
Write-Host "Build complete. Upload the .aab from build\app\outputs\bundle\release\"
Write-Host "Keep $symbolsDir safe — needed to read crash stack traces."
