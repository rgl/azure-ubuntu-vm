#!/bin/bash
set -euxo pipefail

# install dependencies.
sudo apt-get install -y apt-transport-https make unzip jq

# install terraform.
# see https://www.terraform.io/downloads.html
artifact_version='1.17.3' # see https://github.com/hashicorp/terraform/releases
artifact_url=https://releases.hashicorp.com/terraform/$artifact_version/terraform_${artifact_version}_linux_amd64.zip
artifact_path="/tmp/$(basename $artifact_url)"
wget -qO $artifact_path $artifact_url
sudo unzip -o $artifact_path -d /usr/local/bin
rm $artifact_path
CHECKPOINT_DISABLE=1 terraform version

# install azure-cli.
# see https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-linux?pivots=apt&view=azure-cli-latest
azure_cli_version='2.94.1'
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | sudo tee /etc/apt/keyrings/packages.microsoft.com.asc
sudo tee /etc/apt/sources.list.d/azure-cli.list <<EOF
deb [arch=amd64 signed-by=/etc/apt/keyrings/packages.microsoft.com.asc] https://packages.microsoft.com/repos/azure-cli/ "$(lsb_release -cs)" main
EOF
sudo apt-get update
azure_cli_package_version="$(apt-cache madison azure-cli | awk "/$azure_cli_version-/{print \$3}")"
sudo apt-get install -y azure-cli="$azure_cli_package_version"
az --version
