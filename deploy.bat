@echo off
echo ========================================
echo   DUHIGURE MU MIRYANGO Deployment
echo ========================================
echo.

:menu
cls
echo.
echo ========================================
echo   SELECT AN OPTION:
echo ========================================
echo 1. Full Deployment (Minikube + Docker + K8s)
echo 2. Start Minikube
echo 3. Build Docker Image
echo 4. Deploy to Kubernetes
echo 5. Check Status
echo 6. Delete Deployment
echo 7. Get Application URL
echo 8. Run Locally (without Docker)
echo 9. Exit
echo ========================================
echo.
set /p choice="Enter your choice (1-9): "

if "%choice%"=="1" goto full_deploy
if "%choice%"=="2" goto start_minikube
if "%choice%"=="3" goto build_docker
if "%choice%"=="4" goto deploy_k8s
if "%choice%"=="5" goto check_status
if "%choice%"=="6" goto delete_deploy
if "%choice%"=="7" goto get_url
if "%choice%"=="8" goto run_local
if "%choice%"=="9" goto exit
goto menu

:full_deploy
echo.
echo Starting full deployment...
echo.
call :start_minikube
call :build_docker
call :deploy_k8s
timeout /t 10 /nobreak > nul
call :get_url
pause
goto menu

:start_minikube
echo.
echo [1/3] Starting Minikube...
minikube start
if %errorlevel% neq 0 (
    echo Error starting Minikube!
    pause
    exit /b 1
)

echo.
echo [2/3] Enabling ingress addon...
minikube addons enable ingress
if %errorlevel% neq 0 (
    echo Error enabling ingress!
    pause
    exit /b 1
)

echo.
echo [3/3] Setting Docker environment...
for /f "tokens=*" %%i in ('minikube docker-env') do %%i
echo Docker environment set for Minikube
goto :eof

:build_docker
echo.
echo Building Docker image...
docker build -t duhigure-miryango:latest .
if %errorlevel% neq 0 (
    echo Error building Docker image!
    pause
    exit /b 1
)
echo Docker image built successfully
goto :eof

:deploy_k8s
echo.
echo Deploying to Kubernetes...
kubectl apply -f k8s/
if %errorlevel% neq 0 (
    echo Error deploying to Kubernetes!
    pause
    exit /b 1
)
echo Deployed to Kubernetes successfully
goto :eof

:check_status
echo.
echo Checking deployment status...
echo.
echo === PODS ===
kubectl get pods
echo.
echo === SERVICES ===
kubectl get services
echo.
echo === INGRESS ===
kubectl get ingress
pause
goto menu

:delete_deploy
echo.
echo Deleting deployment...
kubectl delete -f k8s/
echo Deployment deleted
pause
goto menu

:get_url
echo.
for /f "tokens=*" %%i in ('minikube ip') do set MINIKUBE_IP=%%i
echo ========================================
echo   APPLICATION URLs
echo ========================================
echo Home Page:     http://%MINIKUBE_IP%
echo Dashboard:     http://%MINIKUBE_IP%/dashboard
echo System Info:   http://%MINIKUBE_IP%/system
echo API:           http://%MINIKUBE_IP%/api
echo ========================================
echo.
echo To open in browser:
echo start http://%MINIKUBE_IP%
pause
goto menu

:run_local
echo.
echo Running application locally...
echo Make sure you have Node.js installed!
npm start
pause
goto menu

:exit
echo.
echo Thank you for using DUHIGURE MU MIRYANGO!
echo.
pause
exit