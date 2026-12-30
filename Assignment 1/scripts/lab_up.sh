#!/bin/bash
# SentryCare lab: each "VM" is an isolated Linux network namespace (own IP stack) on one host.
# Segments: internal 10.10.10.0/24, DMZ 10.10.20.0/24, joined by a router namespace.
set -e
bash "$(dirname "$0")/lab_down.sh"
for n in router kali linux winfs dnsfs portal; do ip netns del $n 2>/dev/null || true; done
ip link del brint 2>/dev/null || true; ip link del brdmz 2>/dev/null || true
for b in brint brdmz; do ip link add $b type bridge; ip link set $b up; done
# attach <namespace> <bridge> <ifname> <ip/cidr>
attach(){ ip netns add $1 2>/dev/null || true; ip link add $1-$3 type veth peer name $3 netns $1
  ip link set $1-$3 master $2 up; ip -n $1 addr add $4 dev $3; ip -n $1 link set $3 up; ip -n $1 link set lo up; }
attach router brint eth0 10.10.10.1/24
attach router brdmz eth1 10.10.20.1/24
ip netns exec router sysctl -qw net.ipv4.ip_forward=1
attach kali   brint eth0 10.10.10.5/24
attach linux  brint eth0 10.10.10.10/24
attach winfs  brint eth0 10.10.10.20/24
attach dnsfs  brdmz eth0 10.10.20.20/24
attach portal brdmz eth0 10.10.20.10/24
for n in kali linux winfs; do ip -n $n route add default via 10.10.10.1; done
for n in dnsfs portal; do ip -n $n route add default via 10.10.20.1; done
# bridged frames must not be filtered by the host firewall
sysctl -qw net.bridge.bridge-nf-call-iptables=0 2>/dev/null || true
