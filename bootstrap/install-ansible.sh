#!/usr/bin/bash

set -e

echo "Updating package lists..."
sudo apt-get update

echo "Installing required packages..."
sudo apt-get install -y software-properties-common
sudo add-apt-repository --yes --update ppa:ansible/ansible

echo "Installing Ansible..."
sudo apt-get install -y ansible

echo "Ansible installation completed."
ansible --version