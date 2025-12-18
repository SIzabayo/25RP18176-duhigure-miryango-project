# deploy-windows.ps1 - Simple Windows Deployment
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   DUHIGURE MU MIRYANGO Deployment     " -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Install dependencies
Write-Host "[1/7] Installing dependencies..." -ForegroundColor Yellow
npm install

# Step 2: Start Minikube
Write-Host "[2/7] Starting Minikube..." -ForegroundColor Yellow
minikube start

# Step 3: Enable ingress
Write-Host "[3/7] Enabling ingress..." -ForegroundColor Yellow
minikube addons enable ingress

# Step 4: Set Docker to use Minikube
Write-Host "[4/7] Setting Docker environment..." -ForegroundColor Yellow
Write-Host "Running: minikube docker-env --shell=powershell" -ForegroundColor Gray
$dockerEnv = minikube docker-env --shell=powershell
Invoke-Expression $dockerEnv
Write-Host "✓ Docker environment configured for Minikube" -ForegroundColor Green

# Step 5: Build Docker image
Write-Host "[5/7] Building Docker image..." -ForegroundColor Yellow
docker build -t duhigure-miryango:latest .
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Docker image built successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Docker build failed" -ForegroundColor Red
    exit 1
}

# Step 6: Deploy to Kubernetes
Write-Host "[6/7] Deploying to Kubernetes..." -ForegroundColor Yellow
kubectl apply -f k8s/
Write-Host "✓ Deployed to Kubernetes" -ForegroundColor Green

# Step 7: Wait and get URL
Write-Host "[7/7] Waiting for deployment..." -ForegroundColor Yellow
Start-Sleep -Seconds 20

$IP = minikube ip
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   ✅ DEPLOYMENT SUCCESSFUL!           " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "🌐 Application URLs:" -ForegroundColor White
Write-Host "   Home Page:     http://$IP" -ForegroundColor Gray
Write-Host "   Dashboard:     http://$IP/dashboard" -ForegroundColor Gray
Write-Host "   System Info:   http://$IP/system" -ForegroundColor Gray
Write-Host "   API:           http://$IP/api" -ForegroundColor Gray
Write-Host ""
Write-Host "🔍 Check status:" -ForegroundColor White
Write-Host "   kubectl get pods" -ForegroundColor Gray
Write-Host "   kubectl get services" -ForegroundColor Gray
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

# Open browser
$answer = Read-Host "`nOpen in browser now? (y/n)"
if ($answer -eq 'y') {
    Start-Process "http://$IP"
}