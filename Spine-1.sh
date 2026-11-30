#!/bin/bash
hostnamectl set-hostname Spine-1
 sed -i "s/^127.0.1.1.*/127.0.1.1 Spine-1/" /etc/hosts
# Evitar que netplan/cloud-init reconfiguren las NIC
rm -f /etc/netplan/*.yaml
echo 'network: {config: disabled}' | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
# Crear script y unit (secciones 6.1), luego:
chmod +x /usr/local/sbin/ovs-fabric.sh
systemctl daemon-reload
systemctl enable --now ovs-fabric.service
