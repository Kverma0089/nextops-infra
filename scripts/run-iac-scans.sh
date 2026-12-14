#!/usr/bin/env bash
set -euo pipefail

terraform_dir="$1"
results_dir="$2"

mkdir -p "$results_dir"
terraform fmt -check -recursive "$terraform_dir" modules

tfsec --minimum-severity HIGH --format json --out "$results_dir/tfsec.json" "$terraform_dir" modules || true
tfsec --minimum-severity HIGH --format sarif --out "$results_dir/tfsec.sarif" "$terraform_dir" modules

checkov -d "$terraform_dir" --framework terraform --output json --output-file "$results_dir/checkov.json" --soft-fail
checkov -d "$terraform_dir" --framework terraform --output sarif --output-file "$results_dir/checkov.sarif" --soft-fail

terrascan scan -t terraform -d "$terraform_dir" -o json > "$results_dir/terrascan.json" || true

trivy config --format json --output "$results_dir/trivy.json" --severity HIGH,CRITICAL --exit-code 1 "$terraform_dir" modules

tflint --chdir="$terraform_dir" --init
tflint --chdir="$terraform_dir" --recursive --minimum-failure-severity=warning --format=json > "$results_dir/tflint.json"

docker run --rm \
  -v "$PWD:/path" \
  checkmarx/kics:latest scan \
  -p "/path/$terraform_dir" \
  -o "/path/$results_dir/kics" \
  --report-formats json,sarif \
  --fail-on high
