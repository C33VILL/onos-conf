#!/bin/bash

hostnamectl set-hostname LEAF2
sed -i "s/^127.0.1.1.*/127.0.1.1 LEAF2/" /etc/hosts
rm -f /etc/netplan/*.yaml
echo 'network: {config: disabled}' | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
chmod +x /usr/local/sbin/ovs-fabric.sh
systemctl daemon-reload
systemctl enable --now ovs-fabric.service
