terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.101"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = "${var.proxmox_api_token_id}=${var.proxmox_api_token_secret}"
  insecure  = true
  ssh {
    agent    = true
    username = "root"
  }
}

resource "proxmox_virtual_environment_file" "user_data" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "grid"

  source_raw {
    file_name = "netlab-user-data.yaml"
    data = templatefile("${path.module}/user-data.yaml.tpl", {
      hostname = "netlab"
      pubkey   = trimspace(file(pathexpand("~/.ssh/id_ed25519.pub")))
    })
  }
}

resource "proxmox_virtual_environment_vm" "netlab" {
  name      = "netlab"
  node_name = "grid"
  vm_id     = 253

  clone {
    vm_id = 9000
    full  = true
  }

  agent { enabled = true }

  cpu {
    cores = 4
    type  = "host"
  }

  memory {
    dedicated = 8192
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 50
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    datastore_id      = "local-lvm"
    user_data_file_id = proxmox_virtual_environment_file.user_data.id

    ip_config {
      ipv4 {
        address = "192.168.0.253/24"
        gateway = "192.168.0.1"
      }
    }
  }
}

output "netlab_ip" {
  value = "192.168.0.253"
}
