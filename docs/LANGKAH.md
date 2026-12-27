# Langkah Konfigurasi

Ganti `<PASSWORD>` dan `<SECRET>` dengan nilai milikmu sendiri. Jangan commit nilai aslinya.

## Persiapan: Audit dan Backup

**DebianServer (root)**

```
B=/root/backup-t14-$(date +%F-%H%M); mkdir -p "$B"; chmod 700 "$B"
iptables-save > "$B/iptables.v4"
ip6tables-save > "$B/ip6tables.v6"
nft list ruleset > "$B/nftables.rules"
tar czf "$B/config.tar.gz" --ignore-failed-read /etc/iptables \
  /etc/nftables.conf /etc/fail2ban /etc/ssh /etc/network /etc/netplan
```

**MikrotikRouterOS**

```
/export file=backup-t14
/system backup save name=backup-t14 password=<PASSWORD>
```

## Tugas 1: Stateful Firewall IPtables

**DebianServer (root): instalasi dan aturan**

```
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
```

**DebianServer (root): simpan permanen**

```
systemctl stop rollback-t14.timer
netfilter-persistent save
iptables -L INPUT -v -n --line-numbers
```

## Tugas 2: Fail2ban sebagai IPS

**DebianServer (root)**

```
apt install -y fail2ban
cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
bantime  = 10m
findtime = 5m
maxretry = 3
ignoreip = 127.0.0.1/8 ::1 10.0.2.2
banaction = iptables-multiport

[sshd]
enabled = true
port    = ssh
logpath = %(sshd_log)s
backend = %(sshd_backend)s
EOF
systemctl restart fail2ban
systemctl enable fail2ban
fail2ban-client status sshd
```

## Tugas 3: Firewall dan Address List MikroTik

**MikrotikRouterOS**

```
/ip firewall filter
add chain=input action=accept connection-state=established,related comment="Allow Established & Related"
add chain=input action=drop connection-state=invalid comment="Drop Invalid Connections"
add chain=input action=accept protocol=icmp limit=5,10:packet comment="Limit ICMP Ping"
add chain=input action=drop protocol=icmp comment="Drop Excess Ping"
add chain=input protocol=tcp psd=21,2s,3,1 action=add-src-to-address-list address-list=port_scanners address-list-timeout=1d comment="Detect Port Scanners"
add chain=input src-address-list=port_scanners action=drop comment="Drop Port Scanners"

/ip firewall nat
add chain=dstnat in-interface=ether1 protocol=tcp dst-port=8080 action=dst-nat to-addresses=192.168.10.10 to-ports=80 comment="Port Forwarding Web"
add chain=srcnat protocol=tcp dst-address=192.168.10.10 dst-port=80 connection-nat-state=dstnat action=masquerade comment="Balasan Port Forward"
```

**Laptop host (Command Prompt administrator)**

```
netsh interface ipv4 add address "Ethernet 2" 192.168.137.1 255.255.255.0
ping 192.168.137.2
```

**Laptop host (setelah pengujian)**

```
netsh interface ipv4 delete address "Ethernet 2" 192.168.137.1
```

## Pemindaian Port dengan Nmap

**client-linux (root)**

```
nmap -sS -O -p 1-1000 192.168.10.10
```

## Simulasi Brute Force SSH

**client-linux (root)**

```
ssh -o ConnectTimeout=5 -o NumberOfPasswordPrompts=1 -o PubkeyAuthentication=no user_salah@192.168.10.10
```

**DebianServer (root)**

```
fail2ban-client status sshd
iptables -L f2b-sshd -v -n
```

## SSH Hardening

**DebianServer (root)**

```
cat > /etc/ssh/sshd_config.d/10-hardening.conf <<'EOF'
PermitRootLogin no
PermitEmptyPasswords no
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
EOF
sshd -t && systemctl reload ssh
```

## Web Server HTTPS dan HSTS

**DebianServer (root)**

```
a2enmod ssl headers
mkdir -p /etc/ssl/gin
openssl req -x509 -newkey rsa:2048 -sha256 -days 365 -nodes \
  -keyout /etc/ssl/gin/server-core.key -out /etc/ssl/gin/server-core.crt \
  -subj "/CN=server-core.gin.co.id" \
  -addext "subjectAltName=DNS:server-core.gin.co.id,DNS:mail.gin.co.id,DNS:www.gin.co.id,IP:192.168.10.10"

# /etc/apache2/sites-available/gin-web.conf
<VirtualHost *:80>
    ServerName server-core.gin.co.id
    Redirect permanent / https://server-core.gin.co.id/
</VirtualHost>
<VirtualHost *:443>
    ServerName server-core.gin.co.id
    DocumentRoot /var/www/html
    SSLEngine on
    SSLCertificateFile /etc/ssl/gin/server-core.crt
    SSLCertificateKeyFile /etc/ssl/gin/server-core.key
    SSLProtocol -all +TLSv1.2 +TLSv1.3
    Header always set Strict-Transport-Security "max-age=31536000"
</VirtualHost>

# /etc/apache2/sites-available/000-default.conf diberi nama sendiri
# ServerName default.gin.co.id

a2ensite gin-web
apache2ctl configtest && systemctl restart apache2
```

## Deteksi Port Scanner pada MikroTik

**client-linux (root)**

```
nmap -sS -p 1-1000 -T4 --max-retries 1 192.168.10.1
```

## Mail Server dan Webmail

**DebianServer (root)**

```
printf 'Subject: Uji Mail T14\n\nTes kirim dari staff1.\n' | sendmail -f staff1@gin.co.id staff2@gin.co.id
openssl s_client -starttls smtp -connect 127.0.0.1:25 -brief </dev/null
openssl s_client -starttls imap -connect 127.0.0.1:143 -brief </dev/null
```

## Proxy Squid

**DebianServer (root): /etc/squid/conf.d/t14.conf**

```
acl lan_t14 src 192.168.10.0/24
acl situs_blokir dstdomain .facebook.com .tiktok.com
http_access deny situs_blokir
http_access allow lan_t14
cache_mem 128 MB
cache_dir ufs /var/spool/squid 500 16 256
```

**client-linux (root)**

```
for i in 1 2; do curl -s -o /dev/null -x http://192.168.10.10:3128 http://deb.debian.org/debian/dists/bookworm/Release; done
```

## Kuota Disk

**DebianServer (root)**

```
truncate -s 200M /srv/kuota.img
mkfs.ext4 -q -O quota -E quotatype=usrquota:grpquota /srv/kuota.img
mount -o loop,usrquota,grpquota /srv/kuota.img /srv/kuota
setquota -u staff1 20480 25600 0 0 /srv/kuota
```

**DebianServer (root)**

```
cp -a /etc/fstab /root/fstab.before-kuota
grep -q ' /srv/kuota ' /etc/fstab || echo '/srv/kuota.img /srv/kuota ext4 loop,usrquota,grpquota,nofail 0 0' >> /etc/fstab
systemctl daemon-reload
umount /srv/kuota && mount /srv/kuota
findmnt /srv/kuota; repquota /srv/kuota
```

## Monitoring: SNMPv3, Syslog, dan Zabbix

**DebianServer (root)**

```
apt update && apt install -y zabbix-agent2
systemctl enable --now zabbix-agent2
ss -lntp | grep 10050
```

## RADIUS dan Captive Portal

**DebianServer dan MikrotikRouterOS**

```
# DebianServer: user uji di mods-config/files/authorize, client 192.168.10.1 di clients.conf
# DebianServer: di dalam blok post-auth pada sites-available/default
update reply { Message-Authenticator := 0x00 }

# MikrotikRouterOS
/radius set [find] address=192.168.10.10 src-address=192.168.10.1 service=wireless,hotspot timeout=3s secret=<SECRET>
/ip hotspot profile set [find name=hsprof1] use-radius=yes
```

## Uji Autentikasi 802.1X (PEAP-MSCHAPv2)

**DebianServer (root)**

```
apt install -y eapoltest
# /root/eap.conf
network={
  key_mgmt=WPA-EAP
  eap=PEAP
  identity="t14user"
  anonymous_identity="anonymous"
  password="<PASSWORD>"
  ca_cert="/etc/ssl/certs/ssl-cert-snakeoil.pem"
  phase2="auth=MSCHAPV2"
}

eapol_test -c /root/eap.conf -a 127.0.0.1 -s <SECRET>
```

## LDAP dan Domain Join

**client-linux (root): /etc/sssd/sssd.conf**

```
[sssd]
services = nss, pam
domains = gin

[domain/gin]
id_provider = ldap
auth_provider = ldap
ldap_uri = ldap://192.168.10.10
ldap_search_base = dc=gin,dc=co,dc=id
ldap_id_use_start_tls = true
ldap_tls_reqcert = demand
ldap_tls_cacert = /etc/ssl/certs/gin-server-core.crt
cache_credentials = true
```

## Akses Terbatas dari VLAN Guest ke Server

**MikrotikRouterOS (terminal)**

```
/ip firewall nat add chain=dstnat in-interface=vlan30-guest dst-address=192.168.30.1 protocol=tcp dst-port=8443 action=dst-nat to-addresses=192.168.10.10 to-ports=443 comment="T14-XVLAN web"
/ip firewall nat add chain=dstnat in-interface=vlan30-guest dst-address=192.168.30.1 protocol=udp dst-port=5353 action=dst-nat to-addresses=192.168.10.10 to-ports=53 comment="T14-XVLAN dns"
/ip firewall nat add chain=srcnat src-address=192.168.30.0/24 dst-address=192.168.10.10 action=masquerade comment="T14-XVLAN snat"
/ip firewall filter add chain=forward in-interface=vlan30-guest dst-address=192.168.10.10 connection-nat-state=dstnat action=accept comment="T14-XVLAN allow" place-before=[:pick [find where chain=forward action=drop dynamic=no] 0]
```

## Penyesuaian Domain ke gin.co.id

**DebianServer (root): mail dan hostname**

```
echo gin.co.id > /etc/mailname
postconf -e myhostname=server-core.gin.co.id mydomain=gin.co.id myorigin=/etc/mailname
# gin.co.id juga ditambahkan ke mydestination
systemctl reload postfix
hostnamectl set-hostname server-core.gin.co.id
sed -i 's/^127\.0\.1\.1.*/127.0.1.1 server-core.gin.co.id server-core/' /etc/hosts
hostname -f
```

**DebianServer (root): salin direktori LDAP ke suffix baru**

```
# database mdb baru dc=gin,dc=co,dc=id di /var/lib/ldap/gin dibuat dengan ldapadd
slapcat -b <SUFFIX_LAMA> | sed 's/<SUFFIX_LAMA>/dc=gin,dc=co,dc=id/g;s/<DOMAIN_LAMA>/gin.co.id/g' > /root/ldap-gin.ldif
systemctl stop slapd
slapadd -b dc=gin,dc=co,dc=id -l /root/ldap-gin.ldif
chown -R openldap:openldap /var/lib/ldap/gin
systemctl start slapd
```

**client-linux (root): uji dari sisi klien**

```
dig @192.168.10.10 server-core.gin.co.id +short
dig @192.168.10.10 MX gin.co.id +short
echo | openssl s_client -connect 192.168.10.10:443 -servername server-core.gin.co.id 2>/dev/null | openssl x509 -noout -subject -ext subjectAltName
```

## Verifikasi Akhir

**client-linux (root)**

```
dig @192.168.10.10 server-core.gin.co.id +short
dig @192.168.10.10 -x 192.168.10.10 +short
nmap -sS -p 22,53,80,389,443,445,2049,3128 192.168.10.10
```

## A. Server mati atau layanan berhenti

**DebianServer (root)**

```
systemctl stop named
systemctl start named
journalctl -u named --since today --no-pager | grep -E 'Stopping|Stopped|Started' | tail -n 6
```
