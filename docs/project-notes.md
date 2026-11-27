# Project 01 — Ansible Web Server Deployment

A learning project that uses Vagrant and VirtualBox to create an Ansible controller and two Ubuntu web servers, then uses an Ansible role to install Nginx and deploy a host-specific page.

## 1. Environment and Architecture

| VM | Private IP | Purpose |
|---|---|---|
| `ansible-vm` | `192.168.100.10` | Ansible controller |
| `web-vm-1` | `192.168.100.20` | Nginx web server |
| `web-vm-2` | `192.168.100.30` | Nginx web server |

All machines use the `ubuntu/jammy64` (Ubuntu 22.04) Vagrant box. The controller and web VMs are each assigned 1024 MB of memory and one CPU.

The host's `./ansible` directory is mounted on `ansible-vm` at `/home/vagrant/ansible`. The `bootstrap/install-ansible.sh` script is run by Vagrant only when provisioning `ansible-vm`.

## 2. Actual Project Layout

```text
.
├── Vagrantfile
├── README.md
├── bootstrap/
│   └── install-ansible.sh
├── docs/
│   └── project-notes.md
└── ansible/
    ├── ansible.cfg
    ├── webservers.yml
    ├── inventory/
    │   ├── hosts.ini
    │   └── host_vars/
    │       ├── web-vm-1.yml
    │       └── web-vm-2.yml
    ├── playbooks/
    │   └── site.yml
    └── roles/
        └── nginx/
            ├── defaults/main.yml
            ├── files/index.html
            ├── handlers/main.yml
            ├── meta/main.yml
            ├── tasks/main.yml
            ├── templates/index.html.j2
            └── vars/main.yml
```

There is no `ansible/inventory/group_vars/` directory in the repository. The `host_vars` directory contains the only inventory variables.

`ansible/webservers.yml` currently contains one variable:

```yaml
---
website_title: Nginx Web Server
```

It is not a playbook and is not inside the inventory, so it is not loaded by the `site.yml` play. The role's `defaults/main.yml` already provides the same `website_title` value.

## 3. VM Provisioning

Run these commands from the repository root on the Windows host:

```powershell
vagrant up
vagrant status
vagrant ssh ansible-vm
```

The Vagrant configuration defines all three machines. It also assigns private network addresses and shares the `ansible` directory only with `ansible-vm`.

## 4. Ansible Installation

`bootstrap/install-ansible.sh` is executed as a shell provisioner on `ansible-vm`. It:

1. Updates `apt` package lists.
2. Installs `software-properties-common`.
3. Adds the Ansible PPA.
4. Installs Ansible.
5. Prints the installed Ansible version.

The script uses `/usr/bin/bash` and fails immediately if a command exits with an error because it sets `-e`.

## 5. Inventory and Ansible Configuration

The inventory is `ansible/inventory/hosts.ini`:

```ini
[webservers]
web-vm-1 ansible_host=192.168.100.20
web-vm-2 ansible_host=192.168.100.30
```

The controller configuration is `ansible/ansible.cfg`:

```ini
[defaults]
inventory = ./inventory/hosts.ini
roles_path = ./roles
host_key_checking = False
```

The relative paths work when the controller runs commands from `/home/vagrant/ansible`. Host-key checking is disabled for this local lab environment.

Before running Ansible, configure SSH key authentication from the controller to the `vagrant` account on both web servers. Passwordless SSH is not configured by Vagrant or the repository itself.

Test the inventory and SSH reachability from the controller:

```bash
cd /home/vagrant/ansible
ansible --version
ansible webservers -m ping
```

Successful connectivity produces `pong` from both inventory hosts.

## 6. Variables

### Host variables

`ansible/inventory/host_vars/web-vm-1.yml`:

```yaml
---
server_name: Web Server 1
```

`ansible/inventory/host_vars/web-vm-2.yml`:

```yaml
---
server_name: Web Server 2
```

Ansible loads these files automatically because they are in the inventory's `host_vars` directory.

### Nginx role defaults

`ansible/roles/nginx/defaults/main.yml` defines:

```yaml
---
nginx_package_name: nginx
nginx_service_name: nginx
nginx_document_root: /var/www/html
nginx_index_file: index.html

website_title: Nginx Web Server
server_name: Default Web Server
```

The host-specific `server_name` overrides the role default for each web server. No `vars/main.yml` values or group variables override these defaults.

## 7. Nginx Role

The role tasks in `ansible/roles/nginx/tasks/main.yml`:

- Refresh the apt cache.
- Install the package named by `nginx_package_name`.
- Start and enable the service named by `nginx_service_name`.
- Render `ansible/roles/nginx/templates/index.html.j2` to `/var/www/html/index.html`.

The deployed template is:

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>{{ website_title }}</title>
</head>
<body>
    <h1>Hello from {{ server_name }}!</h1>
</body>
</html>
```

The role also contains `ansible/roles/nginx/files/index.html`, but the tasks use `ansible.builtin.template`, so this static file is not currently deployed. The `handlers` and `meta` directories contain empty `main.yml` files.

## 8. Playbook

`ansible/playbooks/site.yml` applies the `nginx` role to all hosts in the `webservers` inventory group:

```yaml
---
- name: Configure Web Servers
  hosts: webservers
  become: true

  roles:
    - nginx
```

Privilege escalation is enabled by `become: true`, so the apt and file operations run as root.

## 9. Deploy and Verify

From `/home/vagrant/ansible` on the controller:

```bash
# Inspect inventory and variables
ansible-inventory --graph
ansible webservers -m debug -a "var=server_name"

# Validate syntax
ansible-playbook --syntax-check playbooks/site.yml

# Deploy
ansible-playbook playbooks/site.yml
```

Verify Nginx with Ansible:

```bash
ansible webservers -b -m command -a "systemctl is-active nginx"
```

Verify the generated pages from the controller or from a host with network access:

```bash
curl http://192.168.100.20
curl http://192.168.100.30
```

The first server should contain `Hello from Web Server 1!`, and the second should contain `Hello from Web Server 2!`. Both pages use the `<title>Nginx Web Server</title>` title supplied by the role default.

Running the playbook again should make no changes when the hosts already match the desired state.

## 10. Repository Notes

- The playbook, inventory, role, and shared Ansible configuration are all located under `ansible/`.
- SSH key setup and inventory user settings are manual configuration steps; they are not automated in the Vagrantfile or bootstrap script.
- The static file in `roles/nginx/files/` is unused by the current task file.
- The role's handlers and metadata directories are present but currently empty.
- `ansible/webservers.yml` is separate from the inventory and is not referenced by the site playbook.
