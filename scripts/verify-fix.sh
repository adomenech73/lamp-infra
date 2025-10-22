#!/bin/bash
echo "🔍 Verifying module files for duplicates..."

# Check compute main.tf for duplicates
echo "=== Checking modules/compute/main.tf ==="
if grep -c "module \"alb\"" modules/compute/main.tf | grep -q "2"; then
  echo "❌ DUPLICATE FOUND: module alb is defined multiple times"
else
  echo "✅ No duplicate module alb found"
fi

if grep -c "user_data_vars" modules/compute/main.tf | grep -q "2"; then
  echo "❌ DUPLICATE FOUND: user_data_vars is defined multiple times"
else
  echo "✅ No duplicate user_data_vars found"
fi

# Check for duplicate variables
echo "=== Checking for duplicate variables ==="
for module in $(find modules -name "variables.tf" -type f); do
  if grep -q "variable \"aws_region\"" "$module"; then
    echo "❌ DUPLICATE: $module contains aws_region variable"
  fi
  if grep -q "variable \"account_id\"" "$module"; then
    echo "❌ DUPLICATE: $module contains account_id variable"
  fi
  if grep -q "variable \"use_localstack\"" "$module"; then
    echo "❌ DUPLICATE: $module contains use_localstack variable"
  fi
done

echo "✅ Verification complete"
