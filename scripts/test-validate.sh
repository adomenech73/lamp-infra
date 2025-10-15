#!/bin/bash
# Validate test environment configuration

set -e

echo "🔍 Validating Test Environment Configuration..."

export TF_VAR_use_localstack=true
export TF_VAR_environment=test

cd environments/test

echo "📝 Validating networking..."
terragrunt validate --terragrunt-working-dir networking

echo "📝 Validating security..."
terragrunt validate --terragrunt-working-dir security

echo "📝 Validating LAMP stack..."
terragrunt validate --terragrunt-working-dir lamp-stack

echo "✅ All test configurations are valid!"
