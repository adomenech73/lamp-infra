#!/bin/bash
# Destroy LocalStack deployments

set -e

echo "🧹 Destroying LocalStack deployments..."

# Destroy prod environment
echo "🗑️  Destroying PROD environment..."
cd environments/prod
terragrunt run-all destroy --auto-approve

# Destroy test environment
echo "🗑️  Destroying TEST environment..."
cd ../test
terragrunt run-all destroy --auto-approve

# Stop LocalStack
echo "🛑 Stopping LocalStack..."
cd ../..
docker-compose down

echo "✅ All LocalStack resources destroyed!"
