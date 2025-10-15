#!/bin/bash
# Deploy test environment with LocalStack

set -e

echo "🚀 Deploying Test Environment to LocalStack..."

# Set environment variables for test
export TF_VAR_use_localstack=true
export TF_VAR_environment=test
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-west-2

# Use mock values for sensitive variables in test
export TF_VAR_db_password="mock-test-password-123"
export TF_VAR_key_name="test-lamp-key"

cd environments/test

echo "📋 Planning deployment..."
terragrunt run-all plan --terragrunt-non-interactive

echo "🛠️ Applying configuration..."
terragrunt run-all apply --terragrunt-non-interactive

echo "✅ Test environment deployment complete!"

# Display outputs
echo "📊 Deployment Outputs:"
terragrunt output --terragrunt-working-dir lamp-stack
