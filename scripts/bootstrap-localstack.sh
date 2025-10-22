#!/bin/bash
# Bootstrap LocalStack with required resources

set -e

echo "🚀 Bootstrapping LocalStack..."

# Check if LocalStack is running
if ! curl -s http://localhost:4566/_localstack/health > /dev/null; then
    echo "❌ LocalStack is not running on localhost:4566"
    echo "   Start it with: docker-compose up -d"
    exit 1
fi

echo "📦 Creating S3 bucket for Terraform state..."
aws --endpoint-url=http://localhost:4566 s3 mb s3://terraform-state-000000000000 --region us-east-1 || echo "Bucket might already exist"

echo "🔒 Creating DynamoDB table for state locking..."
aws --endpoint-url=http://localhost:4566 dynamodb create-table \
    --table-name terraform-locks \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --region us-east-1 2>/dev/null || echo "Table might already exist"

echo "✅ LocalStack bootstrapped and ready!"
echo "   You can now run: ./scripts/deploy-local.sh"
