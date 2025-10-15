#!/bin/bash
# Destroy test environment

set -e

echo "🧹 Destroying Test Environment..."

export TF_VAR_use_localstack=true
export TF_VAR_environment=test
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-west-2

cd environments/test

terragrunt run-all destroy --terragrunt-non-interactive

echo "✅ Test environment destroyed!"
