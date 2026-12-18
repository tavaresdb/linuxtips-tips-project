#!/bin/bash
set -euo pipefail

# Update so
apt-get update -y

# Create a folder
sudo -u ubuntu mkdir -p /home/ubuntu/actions-runner

# Download the latest runner package
sudo -u ubuntu curl \
  -o /home/ubuntu/actions-runner/actions-runner-linux-x64-${runner_version}.tar.gz \
  -fL https://github.com/actions/runner/releases/download/v${runner_version}/actions-runner-linux-x64-${runner_version}.tar.gz

# Extract the installer
sudo -u ubuntu tar \
  xzf /home/ubuntu/actions-runner/actions-runner-linux-x64-${runner_version}.tar.gz \
  -C /home/ubuntu/actions-runner