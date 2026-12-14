#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y jq curl unzip

if ! command -v tfsec >/dev/null 2>&1; then
  go install github.com/aquasecurity/tfsec/cmd/tfsec@v1.28.14
  sudo ln -sf "$(go env GOPATH)/bin/tfsec" /usr/local/bin/tfsec
fi

python3 -m pip install --user checkov
python3 -m pip show checkov >/dev/null
export PATH="$HOME/.local/bin:$PATH"

curl -sSfL "$(curl -s https://api.github.com/repos/tenable/terrascan/releases/latest | jq -r '.assets[] | select(.name | test("Linux_x86_64.tar.gz$")) | .browser_download_url')" -o /tmp/terrascan.tar.gz
sudo tar -xzf /tmp/terrascan.tar.gz -C /usr/local/bin terrascan

if ! command -v tflint >/dev/null 2>&1; then
  curl -sSfL https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash
fi

curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sudo sh -s -- -b /usr/local/bin

curl -sSfL https://raw.githubusercontent.com/open-policy-agent/conftest/main/install.sh | sudo bash -s -- -b /usr/local/bin
