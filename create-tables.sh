#!/bin/sh

echo "Waiting for DynamoDB logic to boot up..."
sleep 5

echo "Creating Users tables..."
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-users-dev-users --attribute-definitions AttributeName=email,AttributeType=S AttributeName=id,AttributeType=S --key-schema AttributeName=email,KeyType=HASH --global-secondary-indexes "IndexName=UserIdIndex,KeySchema=[{AttributeName=id,KeyType=HASH}],Projection={ProjectionType=ALL}" --billing-mode PAY_PER_REQUEST
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-users-dev-profiles --attribute-definitions AttributeName=user_id,AttributeType=S --key-schema AttributeName=user_id,KeyType=HASH --billing-mode PAY_PER_REQUEST
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-users-dev-reputation --attribute-definitions AttributeName=user_id,AttributeType=S --key-schema AttributeName=user_id,KeyType=HASH --billing-mode PAY_PER_REQUEST

echo "Creating Market tables..."
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-market-dev-offers --attribute-definitions AttributeName=id,AttributeType=S AttributeName=user_id,AttributeType=S AttributeName=created_at,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --global-secondary-indexes "IndexName=UserOffersIndex,KeySchema=[{AttributeName=user_id,KeyType=HASH},{AttributeName=created_at,KeyType=RANGE}],Projection={ProjectionType=ALL}" --billing-mode PAY_PER_REQUEST
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-market-dev-external-rates --attribute-definitions AttributeName=id,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST

echo "Creating Transactions tables..."
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-transactions-dev-trades --attribute-definitions AttributeName=id,AttributeType=S AttributeName=buyer_id,AttributeType=S AttributeName=seller_id,AttributeType=S AttributeName=created_at,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --global-secondary-indexes "IndexName=BuyerTradesIndex,KeySchema=[{AttributeName=buyer_id,KeyType=HASH},{AttributeName=created_at,KeyType=RANGE}],Projection={ProjectionType=ALL}" "IndexName=SellerTradesIndex,KeySchema=[{AttributeName=seller_id,KeyType=HASH},{AttributeName=created_at,KeyType=RANGE}],Projection={ProjectionType=ALL}" --billing-mode PAY_PER_REQUEST
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-transactions-dev-bank-accounts --attribute-definitions AttributeName=id,AttributeType=S AttributeName=user_id,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --global-secondary-indexes "IndexName=UserAccountsIndex,KeySchema=[{AttributeName=user_id,KeyType=HASH}],Projection={ProjectionType=ALL}" --billing-mode PAY_PER_REQUEST

echo "Creating Disputes tables..."
aws dynamodb create-table --endpoint-url http://dynamodb:8000 --region us-east-1 --table-name kambiop2p-disputes-dev-disputes --attribute-definitions AttributeName=id,AttributeType=S AttributeName=trade_id,AttributeType=S AttributeName=reporter_id,AttributeType=S AttributeName=created_at,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --global-secondary-indexes "IndexName=TradeDisputesIndex,KeySchema=[{AttributeName=trade_id,KeyType=HASH}],Projection={ProjectionType=ALL}" "IndexName=UserDisputesIndex,KeySchema=[{AttributeName=reporter_id,KeyType=HASH},{AttributeName=created_at,KeyType=RANGE}],Projection={ProjectionType=ALL}" --billing-mode PAY_PER_REQUEST

echo "Table initialization complete!"
