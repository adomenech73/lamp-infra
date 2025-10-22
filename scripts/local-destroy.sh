#!/bin/bash
# Destroy local environment

set -e

echo "🧹 Destroying Local Environment..."

export TF_VAR_environment=local
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

cd environments/local

terragrunt run-all destroy --terragrunt-non-interactive

echo "✅ Local environment destroyed!"
