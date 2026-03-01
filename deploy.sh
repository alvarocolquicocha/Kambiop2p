#!/bin/bash
# ============================================
# KambioP2P - Script de Despliegue Serverless
# ============================================
# Uso: ./deploy.sh [stage]
# Ejemplo: ./deploy.sh dev
#          ./deploy.sh prod

STAGE=${1:-dev}

echo "=========================================="
echo " KambioP2P - Desplegando en stage: $STAGE"
echo "=========================================="

# Verificar AWS CLI
if ! command -v aws &> /dev/null; then
    echo "ERROR: AWS CLI no está instalado. Ejecuta: pip install awscli"
    exit 1
fi

# Verificar Serverless
if ! command -v serverless &> /dev/null; then
    echo "ERROR: Serverless Framework no está instalado. Ejecuta: npm install -g serverless"
    exit 1
fi

# Verificar credenciales AWS
echo "Verificando credenciales AWS..."
aws sts get-caller-identity > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "ERROR: Credenciales AWS no configuradas. Ejecuta: aws configure"
    exit 1
fi
echo "Credenciales AWS OK"

# ----- 1. DEPLOY MICROSERVICIOS -----
echo ""
echo ">>> [1/5] Desplegando microservice-users..."
cd microservice-users
npm install --save-dev serverless-offline serverless-dynamodb-local 2>/dev/null
serverless deploy --stage $STAGE
USERS_URL=$(serverless info --stage $STAGE 2>/dev/null | grep -oP 'https://[a-z0-9]+\.execute-api\.[a-z0-9-]+\.amazonaws\.com')
echo "Users API: $USERS_URL"
cd ..

echo ""
echo ">>> [2/5] Desplegando microservice-market..."
cd microservice-market
npm install --save-dev serverless-offline serverless-dynamodb-local 2>/dev/null
serverless deploy --stage $STAGE
MARKET_URL=$(serverless info --stage $STAGE 2>/dev/null | grep -oP 'https://[a-z0-9]+\.execute-api\.[a-z0-9-]+\.amazonaws\.com')
echo "Market API: $MARKET_URL"
cd ..

echo ""
echo ">>> [3/5] Desplegando microservice-transactions..."
cd microservice-transactions
npm install --save-dev serverless-offline serverless-dynamodb-local 2>/dev/null
serverless deploy --stage $STAGE
TRANSACTIONS_URL=$(serverless info --stage $STAGE 2>/dev/null | grep -oP 'https://[a-z0-9]+\.execute-api\.[a-z0-9-]+\.amazonaws\.com')
echo "Transactions API: $TRANSACTIONS_URL"
cd ..

echo ""
echo ">>> [4/5] Desplegando microservice-disputes..."
cd microservice-disputes
npm install --save-dev serverless-offline serverless-dynamodb-local 2>/dev/null
serverless deploy --stage $STAGE
DISPUTES_URL=$(serverless info --stage $STAGE 2>/dev/null | grep -oP 'https://[a-z0-9]+\.execute-api\.[a-z0-9-]+\.amazonaws\.com')
echo "Disputes API: $DISPUTES_URL"
cd ..

# ----- 2. CONFIGURAR Y DEPLOY FRONTEND -----
echo ""
echo ">>> [5/5] Configurando y desplegando Frontend..."
cd frontend

# Crear archivo .env.production con las URLs reales
cat > .env.production << EOF
REACT_APP_USERS_API_URL=${USERS_URL}/${STAGE}
REACT_APP_MARKET_API_URL=${MARKET_URL}/${STAGE}
REACT_APP_TRANSACTIONS_API_URL=${TRANSACTIONS_URL}/${STAGE}
REACT_APP_DISPUTES_API_URL=${DISPUTES_URL}/${STAGE}
EOF

echo "Archivo .env.production creado con las URLs de API Gateway"

# Instalar dependencias y construir
npm install
npm run build

# Desplegar a S3
serverless deploy --stage $STAGE

cd ..

echo ""
echo "=========================================="
echo " DESPLIEGUE COMPLETADO EXITOSAMENTE"
echo "=========================================="
echo ""
echo " URLs de las APIs:"
echo "   Users:        $USERS_URL/$STAGE"
echo "   Market:       $MARKET_URL/$STAGE"
echo "   Transactions: $TRANSACTIONS_URL/$STAGE"
echo "   Disputes:     $DISPUTES_URL/$STAGE"
echo ""
echo " Frontend:"
echo "   http://kambiop2p-frontend-${STAGE}.s3-website-us-east-1.amazonaws.com"
echo ""
echo "=========================================="
