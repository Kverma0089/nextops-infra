#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

terraform_dir="$1"
results_dir="$2"
failures=0

mkdir -p "$results_dir"

run_gate() {
  "$@" || failures=1
}

run_gate checkov -d "$terraform_dir" --framework terraform --output json > "$results_dir/checkov-environment.json"
run_gate checkov -d modules --framework terraform --output json > "$results_dir/checkov-modules.json"

run_gate trivy config --format json --output "$results_dir/trivy-environment.json" --severity HIGH,CRITICAL --exit-code 1 "$terraform_dir"
run_gate trivy config --format json --output "$results_dir/trivy-modules.json" --severity HIGH,CRITICAL --exit-code 1 modules

mkdir -p "$results_dir/kics-environment" "$results_dir/kics-modules"
run_gate docker run --rm \
  -v "$PWD:/path" \
  -v "$results_dir:/results" \
  checkmarx/kics:latest scan \
  -p "/path/$terraform_dir" \
  -o /results/kics-environment \
  --report-formats json \
  --fail-on high

run_gate docker run --rm \
  -v "$PWD:/path" \
  -v "$results_dir:/results" \
  checkmarx/kics:latest scan \
  -p /path/modules \
  -o /results/kics-modules \
  --report-formats json \
  --fail-on high

run_gate tflint --config="$PWD/.tflint.hcl" --chdir="$terraform_dir" --init
run_gate tflint --config="$PWD/.tflint.hcl" --chdir="$terraform_dir" --recursive --minimum-failure-severity=warning --format=json > "$results_dir/tflint.json"
run_gate tflint --config="$PWD/.tflint.hcl" --chdir=modules --recursive --minimum-failure-severity=warning --format=json > "$results_dir/tflint-modules.json"

exit "$failures"
