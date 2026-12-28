#!/bin/sh
# Aturan dasar Tugas 1. Ada timer rollback 5 menit sebelum policy DROP.
# Port LDAP, Samba, NFS, dan Squid dibuka pada tahap integrasi dan belum ada di skrip ini.
# Sesuaikan alamat IP sebelum dipakai.

apt update && DEBIAN_FRONTEND=noninteractive apt install -y iptables iptables-persistent

systemd-run --on-active=5min --unit=rollback-t14 /bin/sh -c 'iptables -P INPUT ACCEPT; iptables -P FORWARD ACCEPT; iptables -F; ip6tables -P INPUT ACCEPT; ip6tables -F'

iptables -P INPUT ACCEPT
iptables -F; iptables -X; iptables -t nat -F; iptables -t nat -X
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -j ACCEPT
iptables -A INPUT -p tcp --dport 53 -j ACCEPT
iptables -A INPUT -p udp --dport 53 -j ACCEPT
iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -m limit --limit 1/s --limit-burst 4 -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP
iptables -A INPUT -s 192.168.10.50 -p tcp -m multiport --dports 25,110,143,587,993,995 -j ACCEPT
iptables -A INPUT -s 192.168.10.1 -p udp --dport 514 -j ACCEPT
iptables -A INPUT -s 192.168.10.1 -p tcp --dport 514 -j ACCEPT
iptables -A INPUT -s 192.168.10.1 -p udp --dport 2055 -j ACCEPT
iptables -A INPUT -s 192.168.10.1,192.168.20.1 -p udp -m multiport --dports 1812,1813 -j ACCEPT
iptables -A INPUT -s 192.168.10.0/24 -p tcp --dport 10051 -j ACCEPT
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT
iptables -P INPUT DROP

ip6tables -F
ip6tables -A INPUT -i lo -j ACCEPT
ip6tables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
ip6tables -A INPUT -p ipv6-icmp -j ACCEPT
ip6tables -P INPUT DROP
