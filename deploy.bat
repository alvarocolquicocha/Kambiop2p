@echo off
REM ============================================
REM KambioP2P - Script de Despliegue Serverless (Windows)
REM ============================================
REM Uso: deploy.bat [stage]
REM Ejemplo: deploy.bat dev

SET STAGE=%1
IF "%STAGE%"=="" SET STAGE=dev

echo ==========================================
echo  KambioP2P - Desplegando en stage: %STAGE%
echo ==========================================

REM Verificar AWS CLI
aws --version >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo ERROR: AWS CLI no esta instalado. Ejecuta: pip install awscli
    exit /b 1
)

REM Verificar Serverless
serverless --version >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo ERROR: Serverless Framework no esta instalado. Ejecuta: npm install -g serverless
    exit /b 1
)

REM Verificar credenciales
echo Verificando credenciales AWS...
aws sts get-caller-identity >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo ERROR: Credenciales AWS no configuradas. Ejecuta: aws configure
    exit /b 1
)
echo Credenciales AWS OK

REM ----- 1. DEPLOY MICROSERVICIOS -----
echo.
echo [1/5] Desplegando microservice-users...
pushd microservice-users
call npm install --save-dev serverless-offline serverless-dynamodb-local 2>nul
call serverless deploy --stage %STAGE%
popd

echo.
echo [2/5] Desplegando microservice-market...
pushd microservice-market
call npm install --save-dev serverless-offline serverless-dynamodb-local 2>nul
call serverless deploy --stage %STAGE%
popd

echo.
echo [3/5] Desplegando microservice-transactions...
pushd microservice-transactions
call npm install --save-dev serverless-offline serverless-dynamodb-local 2>nul
call serverless deploy --stage %STAGE%
popd

echo.
echo [4/5] Desplegando microservice-disputes...
pushd microservice-disputes
call npm install --save-dev serverless-offline serverless-dynamodb-local 2>nul
call serverless deploy --stage %STAGE%
popd

REM ----- 2. DEPLOY FRONTEND -----
echo.
echo [5/5] Configurando y desplegando Frontend...
echo IMPORTANTE: Despues del deploy de los microservicios, copia las URLs
echo de API Gateway que aparecieron en la terminal y actualiza el archivo
echo frontend\.env.production con las URLs reales antes de continuar.
echo.
pause

pushd frontend
call npm install
call npm run build
call serverless deploy --stage %STAGE%
popd

echo.
echo ==========================================
echo  DESPLIEGUE COMPLETADO
echo ==========================================
echo.
echo  Frontend disponible en:
echo  http://kambiop2p-frontend-%STAGE%.s3-website-us-east-1.amazonaws.com
echo.
echo ==========================================
pause
