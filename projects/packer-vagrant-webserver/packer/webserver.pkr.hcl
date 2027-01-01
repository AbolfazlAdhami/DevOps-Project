packer {
  required_plugins {
    vagrant = {
      source  = "github.com/hashicorp/vagrant"
      version = ">= 1.1.0"
    }
  }
}

variable "base_box" {
  type        = string
  default     = "bento/ubuntu-22.04"
  description = "Vagrant base box used as the starting point for this image."
}

source "vagrant" "ubuntu_webserver" {
  source_path  = var.base_box
  provider     = "virtualbox"
  communicator = "ssh"
  box_name     = "packer-webserver"
  output_dir   = "output"
}

build {
  name    = "packer-webserver"
  sources = ["source.vagrant.ubuntu_webserver"]

  provisioner "shell" {
    script          = "${path.root}/scripts/provision.sh"
    execute_command = "sudo -E sh '{{ .Path }}'"
  }
}