#!/bin/bash
# /usr/local/sbin/ovs-fabric.sh  -- mismo archivo en los 4 switches

### ===== PARAMETROS A REEMPLAZAR =====
CTRL_IP="203.0.113.10"   # <IP_ONOS> publica de GCP.  (Opcion B relay: 198.101.101.1)
CTRL_PORT="6653"
GW="10.10.99.1"          # R1 fa1/0
DNS="8.8.8.8 1.1.1.1"
BR="br0"
### ===================================

case "$(hostname)" in
  Spine-1) DPID="00000000000000a1"; MAC="02:00:00:00:00:a1"; IP="10.10.99.11/24"; PRIO=4096
           PORTS="ens3 ens4 ens5"; EDGE="ens3" ;;
  Spine-2) DPID="00000000000000a2"; MAC="02:00:00:00:00:a2"; IP="10.10.99.12/24"; PRIO=8192
           PORTS="ens3 ens4 ens5"; EDGE="ens3" ;;
  LEAF2)   DPID="00000000000000b2"; MAC="02:00:00:00:00:b2"; IP="10.10.99.22/24"; PRIO=12288
           PORTS="ens3 ens4 ens5 ens6 ens7"; EDGE="ens5 ens6 ens7" ;;
  LEAF3)   DPID="00000000000000b3"; MAC="02:00:00:00:00:b3"; IP="10.10.99.23/24"; PRIO=16384
           PORTS="ens3 ens4 ens5 ens6 ens7"; EDGE="ens5 ens6 ens7" ;;
  *) echo "Hostname no reconocido: $(hostname)"; exit 1 ;;
esac

# 1) NIC fisicas: arriba y sin IP (las gobierna OVS)
for p in $PORTS; do ip addr flush dev "$p" 2>/dev/null; ip link set "$p" up; done

# 2) Bridge OVS: DPID fijo (identidad en ONOS), MAC fija, OpenFlow 1.3
ovs-vsctl --may-exist add-br $BR
ovs-vsctl set bridge $BR other-config:datapath-id=$DPID other-config:hwaddr=$MAC protocols=OpenFlow13
ovs-vsctl set-fail-mode $BR standalone

# 3) Puertos fisicos dentro del bridge
for p in $PORTS; do ovs-vsctl --may-exist add-port $BR $p; done

# 4) RSTP: evita bucles en la malla (prioridad baja = mas probable root)
ovs-vsctl set bridge $BR rstp_enable=true other-config:rstp-priority=$PRIO
for p in $EDGE; do ovs-vsctl set port $p other_config:rstp-port-admin-edge=true; done

# 5) IP de gestion en la interfaz interna del bridge (in-band)
ip link set $BR up
ip addr flush dev $BR
ip addr add $IP dev $BR
ip route replace default via $GW dev $BR
resolvectl dns $BR $DNS 2>/dev/null || true

# 6) Controlador ONOS remoto
ovs-vsctl set-controller $BR tcp:$CTRL_IP:$CTRL_PORT
ovs-vsctl set controller $BR inactivity_probe=10000 max_backoff=5000
echo "[ovs-fabric] $(hostname) configurado"
