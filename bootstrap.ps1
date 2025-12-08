# ────────── 1. Создание папки bin для бинарников ──────────
$bin = "$HOME\bin"
if (-not (Test-Path $bin)) {
  New-Item -ItemType Directory -Path $bin | Out-Null
}

# ────────── 2. Установка kubectl ──────────
$ver = (Invoke-WebRequest -UseBasicParsing https://dl.k8s.io/release/stable.txt).Content.Trim()
$kubectlUrl = "https://dl.k8s.io/release/$ver/bin/windows/amd64/kubectl.exe"
Write-Host "Downloading kubectl $ver..."
Invoke-WebRequest -Uri $kubectlUrl -OutFile "$bin\kubectl.exe"
Write-Host "kubectl downloaded to $bin"

# ────────── 3. Установка kind ──────────
$kindLatest = (Invoke-WebRequest -UseBasicParsing https://kind.sigs.k8s.io/dl/latest).Content.Trim()
$kindUrl = "https://kind.sigs.k8s.io/dl/$kindLatest/kind-windows-amd64.exe"
Write-Host "Downloading kind $kindLatest..."
Invoke-WebRequest -Uri $kindUrl -OutFile "$bin\kind.exe"
Write-Host "kind downloaded to $bin"

# ────────── 4. Установка Helm ──────────
$githubApi = "https://api.github.com/repos/helm/helm/releases/latest"
$rel = Invoke-WebRequest -UseBasicParsing $githubApi | ConvertFrom-Json
$tag = $rel.tag_name
$helmZip = "helm-$tag-windows-amd64.zip"
$helmUrl = "https://get.helm.sh/$helmZip"
Write-Host "Downloading Helm $tag..."
Invoke-WebRequest -Uri $helmUrl -OutFile "$bin\helm.zip"
Expand-Archive -LiteralPath "$bin\helm.zip" -DestinationPath "$bin" -Force
Move-Item -Path "$bin\windows-amd64\helm.exe" -Destination "$bin\helm.exe" -Force
Remove-Item -Path "$bin\windows-amd64" -Recurse -Force
Remove-Item -Path "$bin\helm.zip" -Force
Write-Host "Helm installed to $bin"

# ────────── 5. Добавление ~/bin в PATH ──────────
if (-not ($Env:PATH -split ";" | Where-Object { $_ -eq $bin })) {
  [Environment]::SetEnvironmentVariable("PATH", $Env:PATH + ";" + $bin, "User")
  Write-Host "Added $bin to PATH (user scope). You may need to restart your shell."
}

# ────────── 6. Проверка версий ──────────
Write-Host "`n=== Проверяем версии ==="
kubectl version --client
kind version
helm version

# ────────── 7. Создание структуры каталогов внутри существующего k8s-workshop ──────────
$projectDir = Get-Location
Write-Host "`nUsing existing project directory: $projectDir"

$dirs = @(
  "services/api/cmd",
  "services/api/internal",
  "services/frontend/public",
  "services/frontend/src",
  "charts/api",
  "charts/frontend",
  "charts/podinfo",
  "charts/postgres",
  "charts/redis",
  "charts/umbrella",
  "k8s",
  ".github/workflows"
)
foreach ($d in $dirs) {
  if (-not (Test-Path $d)) {
    New-Item -ItemType Directory -Path $d | Out-Null
  }
}

# ────────── 8. Создание пустых файлов ──────────
$files = @(
  "README.md",
  "services/api/go.mod",
  "services/api/Dockerfile",
  "services/frontend/Dockerfile",
  "services/frontend/src/main.js",
  "services/frontend/public/index.html",
  "charts/api/Chart.yaml",
  "charts/api/values.yaml",
  "charts/frontend/Chart.yaml",
  "charts/frontend/values.yaml",
  "charts/podinfo/README.md",
  "charts/postgres/README.md",
  "charts/redis/README.md",
  "charts/umbrella/Chart.yaml",
  "charts/umbrella/values.yaml",
  "k8s/kind-cluster.yaml",
  "k8s/ingress.yaml",
  ".github/workflows/ci.yaml",
  ".github/workflows/cd.yaml"
)
foreach ($f in $files) {
  if (-not (Test-Path $f)) {
    New-Item -ItemType File -Path $f | Out-Null
  }
}

Write-Host "`n✅ Bootstrap проекта k8s-workshop завершён. Всё готово для шага 1."
