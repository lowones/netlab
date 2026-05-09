variable "proxmox_endpoint" {
  type    = string
  default = "https://192.168.0.122:8006/"
}

variable "proxmox_api_token_id" {
  type = string
}

variable "proxmox_api_token_secret" {
  type      = string
  sensitive = true
}
