
Vagrant.configure("2") do |config|

  config.vm.box = "ubuntu/jammy64"

  # Ansible
  config.vm.define "ansible-vm" do |ansible|
    ansible.vm.hostname = "ansible-vm"
    ansible.vm.network "private_network", ip: "192.168.100.10"
    ansible.vm.synced_folder "./ansible", "/home/vagrant/ansible"

    ansible.vm.provider "virtualbox" do |vb|
      vb.memory = 1024
      vb.cpus = 1
    end

    # Install Ansible on the Ansible VM
    ansible.vm.provision "shell",
      path: "bootstrap/install-ansible.sh"
  end

  # Web Server 1
  config.vm.define "web-vm-1" do |web1|
    web1.vm.hostname = "web-vm-1"
    web1.vm.network "private_network", ip: "192.168.100.20"

    web1.vm.provider "virtualbox" do |vb|
      vb.memory = 1024
      vb.cpus = 1
    end
  end

  # Web Server 2
  config.vm.define "web-vm-2" do |web2|
    web2.vm.hostname = "web-vm-2"
    web2.vm.network "private_network", ip: "192.168.100.30"

    web2.vm.provider "virtualbox" do |vb|
      vb.memory = 1024
      vb.cpus = 1
    end
  end

end