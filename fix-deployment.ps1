# fix-deployment.ps1
Write-Host "Fixing DUHIGURE deployment..." -ForegroundColor Yellow

# 1. Set Docker to Minikube
Write-Host "Setting Docker environment..." -ForegroundColor Gray
minikube docker-env --shell=powershell | Invoke-Expression

# 2. Build image
Write-Host "Building Docker image..." -ForegroundColor Gray
docker build -t duhigure-miryango:latest .

# 3. Delete old deployment
Write-Host "Deleting old deployment..." -ForegroundColor Gray
kubectl delete deployment duhigure-miryango --ignore-not-found=true

# 4. Wait a bit
Start-Sleep -Seconds 5

# 5. Create new deployment YAML
$deploymentYaml = @"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: duhigure-miryango
  labels:
    app: duhigure-miryango
spec:
  replicas: 1
  selector:
    matchLabels:
      app: duhigure-miryango
  template:
    metadata:
      labels:
        app: duhigure-miryango
    spec:
      containers:
      - name: duhigure-app
        image: duhigure-miryango:latest
        imagePullPolicy: Never
        ports:
        - containerPort: 80
        env:
        - name: NODE_ENV
          value: "production"
        - name: PORT
          value: "80"
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "200m"
"@

# 6. Apply deployment
$deploymentYaml | kubectl apply -f -

# 7. Wait for pod
Write-Host "Waiting for pod to start..." -ForegroundColor Gray
Start-Sleep -Seconds 10

# 8. Check status
Write-Host "Checking deployment status..." -ForegroundColor Gray
kubectl get pods
kubectl get deployment

# 9. Check logs if pod exists
$podName = kubectl get pods -l app=duhigure-miryango -o jsonpath='{.items[0].metadata.name}' 2>$null
if ($podName) {
    Write-Host "Pod logs:" -ForegroundColor Yellow
    kubectl logs $podName
}

Write-Host "Done!" -ForegroundColor Green