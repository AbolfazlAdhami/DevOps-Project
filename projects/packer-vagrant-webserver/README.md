# Packer + Vagrant Web Server

Build a reusable VirtualBox Vagrant box with Packer, then run that box locally with Vagrant. Packer starts from the Ubuntu 22.04 Bento box and installs/configures Nginx; Vagrant starts the resulting local box and forwards host port `8080` to guest port `80`.

## Prerequisites

- macOS or Linux host with VirtualBox
- Vagrant
- Packer (with the HashiCorp Vagrant plugin, installed by `packer init`)
- Internet access for the initial base-box download and Ubuntu package installation

The Packer Vagrant builder uses Vagrant to create and package a new box from an existing box. The output is a local `.box` artifact; it is not committed to Git.

## Build and run

From this project directory:

```sh
cd packer
packer init .
packer fmt -check .
packer validate .
packer build .

cd ../vagrant
vagrant up
curl http://127.0.0.1:8080
```

Open <http://127.0.0.1:8080> in a browser. The page should say **Packer + Vagrant web server**.

The first build can take several minutes. It creates `packer/output/packer-webserver.box`, which is ignored by Git. Vagrant refers to that file using a path relative to `vagrant/Vagrantfile`.

## Useful commands

```sh
cd vagrant
vagrant ssh       # inspect the guest
vagrant halt      # stop it
vagrant destroy   # remove the VM (keeps the generated box)
```

To rebuild the image, destroy any running VM first, then run `packer build .` again from `packer/`. If you change the box contents, remove the locally imported Vagrant box before bringing the VM up again:

```sh
vagrant box remove packer-webserver --force
vagrant up
```

## Project structure

```text
packer-vagrant-webserver/
├── README.md
├── packer/
│   ├── webserver.pkr.hcl
│   └── scripts/provision.sh
└── vagrant/Vagrantfile
```

## Troubleshooting

- `packer init` installs the plugin declared in the Packer template. If `packer` is not found, install Packer and retry.
- If VirtualBox cannot start a VM, check that VirtualBox is installed and permitted by the host OS.
- If port `8080` is busy, change the host side of the forwarded-port mapping in `vagrant/Vagrantfile`.
- The base box is `bento/ubuntu-22.04`; Packer and Vagrant need network access to fetch it if it is not already cached.