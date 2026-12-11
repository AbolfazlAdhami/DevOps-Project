variable "do_token" {
  type      = string
  sensitive = true
}
variable "ssh_key_name" { type = string }
variable "droplet_name" { type = string; default = "todo-api" }
variable "region" { type = string; default = "nyc3" }
variable "size" { type = string; default = "s-1vcpu-1gb" }
variable "ssh_source_addresses" {
  description = "CIDR ranges allowed to SSH; restrict to your admin IP."
  type        = list(string)
  default     = ["0.0.0.0/0", "::/0"]
}