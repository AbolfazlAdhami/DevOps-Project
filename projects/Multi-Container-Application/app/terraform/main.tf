data "digitalocean_ssh_key" "deployment" {
  name = var.ssh_key_name
}

resource "digitalocean_droplet" "todo" {
  name       = var.droplet_name
  region     = var.region
  size       = var.size
  image      = "ubuntu-24-04-x64"
  ssh_keys   = [data.digitalocean_ssh_key.deployment.id]
  monitoring = true
  tags       = ["todo-api"]
}

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0600"
  content         = "[todo]\ntodo-server ansible_host=${digitalocean_droplet.todo.ipv4_address} ansible_user=root\n"
}

resource "digitalocean_firewall" "todo" {
  name        = "${var.droplet_name}-firewall"
  droplet_ids = [digitalocean_droplet.todo.id]

  inbound_rule { protocol = "tcp"; port_range = "22"; source_addresses = var.ssh_source_addresses }
  inbound_rule { protocol = "tcp"; port_range = "80"; source_addresses = ["0.0.0.0/0", "::/0"] }
  inbound_rule { protocol = "tcp"; port_range = "443"; source_addresses = ["0.0.0.0/0", "::/0"] }
  outbound_rule { protocol = "tcp"; port_range = "1-65535"; destination_addresses = ["0.0.0.0/0", "::/0"] }
  outbound_rule { protocol = "udp"; port_range = "1-65535"; destination_addresses = ["0.0.0.0/0", "::/0"] }
  outbound_rule { protocol = "icmp"; destination_addresses = ["0.0.0.0/0", "::/0"] }
}