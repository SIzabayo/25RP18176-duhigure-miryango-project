# deploy.ps1
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   DUHIGURE MU MIRYANGO Deployment     " -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan

function Start-Deployment {
    Write-Host "`nStarting deployment..." -ForegroundColor Green
    
    # Step 1: Start Minikube
    Write-Host "`n[1/4] Starting Minikube..." -ForegroundColor Yellow
    minikube start
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Error starting Minikube!" -ForegroundColor Red
        return
    }
    
    # Step 2: Enable ingress
    Write-Host "`n[2/4] Enabling ingress..." -ForegroundColor Yellow
    minikube addons enable ingress
    
    # Step 3: Set Docker environment
    Write-Host "`n[3/4] Setting Docker environment..." -ForegroundColor Yellow
    minikube docker-env | Invoke-Expression
    
    # Step 4: Build Docker image
    Write-Host "`n[4/4] Building Docker image..." -ForegroundColor Yellow
    docker build -t duhigure-miryango:latest .
    
    # Step 5: Deploy to Kubernetes
    Write-Host "`nDeploying to Kubernetes..." -ForegroundColor Yellow
    kubectl apply -f k8s/
    
    # Wait for deployment
    Write-Host "`nWaiting for deployment to be ready..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    
    # Get URL
    $IP = minikube ip
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "   DEPLOYMENT COMPLETE!                " -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "`nApplication URLs:" -ForegroundColor White
    Write-Host "  Home:       http://$IP" -ForegroundColor Gray
    Write-Host "  Dashboard:  http://$IP/dashboard" -ForegroundColor Gray
    Write-Host "  System:     http://$IP/system" -ForegroundColor Gray
    Write-Host "  API:        http://$IP/api" -ForegroundColor Gray
    Write-Host "`n========================================" -ForegroundColor Cyan
}

function Check-Status {
    Write-Host "`nChecking deployment status..." -ForegroundColor Yellow
    kubectl get pods
    kubectl get services
    kubectl get ingress
}

function Delete-Deployment {
    Write-Host "`nDeleting deployment..." -ForegroundColor Yellow
    kubectl delete -f k8s/
    Write-Host "Deployment deleted" -ForegroundColor Green
}

# Run deployment
Start-Deployment

# Ask if user wants to check status
$check = Read-Host "`nDo you want to check deployment status? (y/n)"
if ($check -eq 'y') {
    Check-Status
}

Write-Host "`nDeployment complete!" -ForegroundColor Green