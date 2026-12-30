#!/bin/bash
# Stop only lab daemons (they run inside the lab namespaces) and remove the network.
for n in router kali linux winfs dnsfs portal; do
  for p in $(ip netns pids $n 2>/dev/null); do kill $p; done
done
sleep 2
for n in router kali linux winfs dnsfs portal; do ip netns del $n 2>/dev/null; done
for i in $(ip -o link | awk -F': ' '{print $2}' | cut -d@ -f1 | grep -E -- '-eth[0-9]$|^br(int|dmz)$'); do ip link del $i 2>/dev/null; done
true
