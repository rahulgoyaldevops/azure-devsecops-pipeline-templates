#!/usr/bin/env bash
set -uo pipefail

# Terraform Infrastructure Drift Detection Script
# Exit codes:
#   0 = No drift detected
#   1 = Terraform execution error
#   2 = Infrastructure drift detected

TF_DIR="${1:-.}"

echo "Running Terraform drift check in directory: ${TF_DIR}"
cd "${TF_DIR}" || exit 1

terraform init -input=false >/dev/null

set +e
terraform plan -detailed-exitcode -refresh-only -input=false -no-color
EXIT_CODE=$?
set -e

case "${EXIT_CODE}" in
  0)
    echo "SUCCESS: No infrastructure drift detected."
    exit 0
    ;;
  2)
    echo "WARNING: Infrastructure drift detected!"
    exit 2
    ;;
  *)
    echo "ERROR: Terraform drift check failed with exit code ${EXIT_CODE}."
    exit 1
    ;;
esac
