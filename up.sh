#!/bin/bash
apt update
apt install -y openvswitch-switch tcpdump traceroute iperf3 net-tools curl iputils-ping
systemctl enable --now openvswitch-switch
ovs-vsctl --version
