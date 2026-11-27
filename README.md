# Automated Web Server Deployment with Ansible

A project that uses **Ansible and Vagrant** to automate the deployment and configuration of Nginx web servers.

**Project Type:** Learning
## Overview

The project provisions three Ubuntu VMs:

- **Ansible Controller** — manages the web servers.
- **Web Server 1** — hosts the deployed website.
- **Web Server 2** — hosts the deployed website.

## Architecture

| Machine | IP Address | Role |
|---|---|---|
| ansible-vm | 192.168.100.10 | Controller |
| web-vm-1 | 192.168.100.20 | Web Server |
| web-vm-2 | 192.168.100.30 | Web Server |

## Tech Stack

- **Ansible** — configuration management and automation
- **Vagrant** — VM provisioning
- **VirtualBox** — virtualization
- **Nginx** — web server
- **Jinja2** — dynamic configuration and HTML templates


## Project Structure

```text
├── Vagrantfile
├── bootstrap/
│   └── install-ansible.sh
└── ansible/
    ├── inventory/
    │   ├── hosts.ini
    │   ├── group_vars/
    │   └── host_vars/
    ├── playbooks/
    │   └── site.yml
    └── roles/
        └── nginx/
            ├── defaults/
            ├── templates/
            └── tasks/
```

## Getting Started

### 1. Start the VMs

```bash
vagrant up
```

### 2. Connect to the Controller

```bash
vagrant ssh ansible-vm
```

### 3. Run the Ansible Playbook

```bash
cd /home/vagrant/ansible
ansible-playbook playbooks/site.yml
```

### 4. Verify Deployment

```bash
curl http://192.168.100.20
curl http://192.168.100.30
```