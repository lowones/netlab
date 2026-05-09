# netlab

Containerlab-based network simulator on the homelab. IaC-deployed network fabric for automation development.

## Architecture

- VM: `netlab` (VMID 253, 192.168.0.253), provisioned via Terraform from cloud-init template 9000 on `grid`. 4 vCPU, 8GB RAM, 50GB disk.
- Sim engine: Containerlab 0.75 with Docker. Topologies defined in YAML, each "device" runs as a container (FRR, Arista cEOS, Nokia SR Linux, etc.).
- Starter topology: 3-node FRR triangle running OSPFv2 in Area 0 with point-to-point links and ECMP.

## Layout

    terraform/              # VM provisioning (Proxmox bpg provider)
    ansible/
      playbook.yml          # installs Docker + containerlab, renders FRR configs
      inventory.ini
      topologies/
        frr-3node.clab.yml  # 3-node OSPF triangle

## Operations

Provision/rebuild VM:

    cd terraform && terraform apply -auto-approve

Install/configure containerlab and render topology configs:

    cd ansible && ansible-playbook playbook.yml

Deploy lab on the netlab VM:

    ssh ubuntu@192.168.0.253 'cd /opt/netlab/topologies && sudo containerlab deploy -t frr-3node.clab.yml'

Tear down:

    ssh ubuntu@192.168.0.253 'cd /opt/netlab/topologies && sudo containerlab destroy -t frr-3node.clab.yml'

## Validation

    ssh ubuntu@192.168.0.253 'sudo docker exec clab-frr-3node-r1 vtysh -c "show ip ospf neighbor"'
    ssh ubuntu@192.168.0.253 'sudo docker exec clab-frr-3node-r1 vtysh -c "show ip route ospf"'

## Topology

            r1 (10.0.0.1)
           /             \\
          /               \\
         /                 \\
       r2 (10.0.0.2) ----- r3 (10.0.0.3)

All links use `ip ospf network point-to-point` to skip DR election (which fails on Linux veth).

## Future

- Multi-area OSPF
- BGP between fabric and a simulated WAN
- Integration with Nautobot SoT, render configs from Nautobot data
- Vendor NOS (Arista cEOS, Nokia SR Linux)

