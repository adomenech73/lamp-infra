#!/bin/bash
# Quick test - plan only

set -e

echo "⚡ Quick Test - Planning only"

export TF_VAR_use_localstack=true
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

# Test environment
echo "=== TEST Environment ==="
cd environments/test
terragrunt run-all init
terragrunt run-all plan

# Production environment
echo "=== PROD Environment ==="
cd ../prod
terragrunt run-all init
terragrunt run-all plan

echo "✅ Both environments can be planned successfully!"
