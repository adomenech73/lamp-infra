#!/bin/bash
# Initialize all Terragrunt modules

set -e

echo "Initializing Terragrunt modules..."

# Initialize all modules in test environment
cd environments/test
terragrunt run-all init --terragrunt-non-interactive

echo "Terragrunt initialization complete!"
