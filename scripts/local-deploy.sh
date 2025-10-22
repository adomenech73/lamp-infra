#!/bin/bash
# Deploy local environment to LocalStack

set -e

echo "🚀 Deploying to LocalStack..."

# Set environment variables
export TF_VAR_environment=local
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

echo "🧹 Cleaning up any cached configurations..."
cd environments/local

# Remove any existing generated files
find . -name ".terragrunt-cache" -type d -exec rm -rf {} + 2>/dev/null || true
find . -name "provider.tf" -delete 2>/dev/null || true
find . -name "backend.tf" -delete 2>/dev/null || true

echo "🔧 Initializing modules..."
terragrunt run-all init --non-interactive

echo "📋 Planning deployment..."
terragrunt run-all plan --non-interactive

echo "🛠️ Applying configuration..."
terragrunt run-all apply --non-interactive --auto-approve

echo "✅ Local deployment complete!"

# Display outputs
echo "📊 Deployment Outputs:"
terragrunt output --terragrunt-working-dir lamp-stack
