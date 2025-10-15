#!/bin/bash
# Deploy to LocalStack for testing

set -e

export TF_VAR_use_localstack=true
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

echo "Starting LocalStack deployment..."

cd environments/test
terragrunt run-all apply --terragrunt-non-interactive

echo "LocalStack deployment complete!"
echo "ALB DNS: $(terragrunt output -json | jq -r '.alb_dns_name.value')"
