#!/bin/bash
modprobe bonding && echo bonding | tee /etc/modules-load.d/bonding.conf
