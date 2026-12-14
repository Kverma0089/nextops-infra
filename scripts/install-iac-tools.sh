#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y curl pipx

pipx install checkov
export PATH="$HOME/.local/bin:$PATH"

if ! command -v tflint >/dev/null 2>&1; then
  curl -sSfL https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash
fi

curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sudo sh -s -- -b /usr/local/bin
