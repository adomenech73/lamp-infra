#!/bin/bash
# Complete LocalStack testing script

set -e

echo "🚀 Starting Complete LocalStack Test..."

# Start LocalStack
echo "📦 Starting LocalStack..."
docker-compose up -d localstack

# Wait for LocalStack to be ready
echo "⏳ Waiting for LocalStack to be ready..."
until curl -s http://localhost:4566/_localstack/health | grep -q '"rds": "available"'; do
  sleep 5
  echo "Waiting for LocalStack services..."
done

echo "✅ LocalStack is ready!"

# Create mock resources needed for testing
echo "🔧 Setting up mock resources..."
aws --endpoint-url=http://localhost:4566 iam create-user --user-name terraform --region us-east-1 || true
aws --endpoint-url=http://localhost:4566 iam create-role --role-name terraform --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"ec2.amazonaws.com"},"Action":"sts:AssumeRole"}]}' --region us-east-1 || true

# Test environment
echo "🧪 Testing TEST environment..."
export TF_VAR_use_localstack=true
export TF_VAR_environment=test
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export TF_VAR_db_password="test-password-123"
export TF_VAR_key_name="test-key"

cd environments/test

echo "📋 Initializing test environment..."
terragrunt run-all init

echo "📝 Planning test environment..."
terragrunt run-all plan

echo "🛠️ Applying test environment..."
terragrunt run-all apply --auto-approve

echo "✅ Test environment deployed!"

# Production environment
echo "🏭 Testing PROD environment..."
export TF_VAR_environment=prod
export TF_VAR_db_password="prod-password-123"
export TF_VAR_key_name="prod-key"
export TF_VAR_certificate_arn="arn:aws:acm:us-east-1:000000000000:certificate/test-cert"

cd ../prod

echo "📋 Initializing prod environment..."
terragrunt run-all init

echo "📝 Planning prod environment..."
terragrunt run-all plan

echo "🛠️ Applying prod environment..."
terragrunt run-all apply --auto-approve

echo "✅ Prod environment deployed!"

# Show outputs
echo "📊 Deployment Outputs:"
echo "=== TEST Environment ==="
terragrunt output --terragrunt-working-dir ../test/lamp-stack

echo "=== PROD Environment ==="
terragrunt output --terragrunt-working-dir ./lamp-stack

echo "🎉 All environments deployed successfully to LocalStack!"
echo "🌐 LocalStack Web UI: http://localhost:8055"
