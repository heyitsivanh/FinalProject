#!/bin/bash

set -euxo pipefail

# Update system packages
dnf update -y

# Install Java 17
dnf install -y java-17-amazon-corretto-headless

# Create application directory
mkdir -p /opt/helloworld

# Set directory ownership
chown ec2-user:ec2-user /opt/helloworld

# Verify Java installation
java -version > /opt/helloworld/java-version.txt 2>&1