#!/bin/bash
# Quick test of local environment

set -e

echo "⚡ Quick LocalStack Test"

export TF_VAR_environment=local
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

cd environments/local

echo "=== Initializing Local Environment ==="
terragrunt run-all init

echo "=== Planning Local Environment ==="
terragrunt run-all plan

echo "✅ Local environment can be planned successfully!"
