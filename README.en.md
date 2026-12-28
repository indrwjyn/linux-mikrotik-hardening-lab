[🇮🇩 Bahasa Indonesia](README.md) | 🇬🇧 English

# Linux and MikroTik Network Hardening

Final project lab for a Computer Network Administration course. It hardens a Debian server and a MikroTik router in VirtualBox with a stateful firewall, Fail2ban, VLAN isolation and the integration of 11 services. Results are verified from the client side.

Main configuration files are in [configs/](configs/README.md).

## Topology

![Integrated network topology](docs/images/topologi.png)

Diagram source: [topologi.drawio](docs/topologi.drawio). Labels are in Indonesian.

## Machines

| VM | Role | Address |
|---|---|---|
| MikrotikRouterOS | Router, firewall, NAT, hotspot | 192.168.10.1, 192.168.20.1, 192.168.30.1 |
| DebianServer | Service host | 192.168.10.10 |
| client-linux | Admin and testing client | 192.168.10.20 |
| DebianOS | GUI and Guest client | 192.168.10.50, 192.168.30.199 |

All addresses are private IPs inside a virtual lab. The lab domain is `gin.co.id` and the server hostname is `server-core.gin.co.id`.

## Service status

| No | Service | Status |
|---|---|---|
| 1 | OS, partitions, swap, quota | Tested |
| 2 | SSH hardening | Tested, password login still enabled |
| 3 | DHCP | Partial, no relay |
| 4 | Forward and reverse DNS | Tested |
| 5 | Samba, NFS, LDAP | Partial, Samba/NFS do not use LDAP accounts yet |
| 6 | HTTPS web and HSTS | Tested, self-signed certificate |
| 7 | Mail and webmail | Tested |
| 8 | Squid proxy | Cache tested, not transparent |
| 9 | RADIUS and 802.1X | PEAP tested without a physical AP or CAPsMAN |
| 10 | Monitoring and syslog | Tested |
| 11 | Firewall hardening | Tested |

## Documentation

- [Configuration steps](docs/LANGKAH.md) (Indonesian)

## Limitations

Transparent proxy, DHCP relay, LDAP integration for Samba/NFS, CAPsMAN and 802.1X on a physical access point are not implemented. Certificates are self-signed. This setup is for learning, not production.

## Evidence gallery

### Topology and lab environment

**Figure L.2.** Adapters of MikrotikRouterOS (Host-only, sinergi-lab, NAT)

![Adapters of MikrotikRouterOS (Host-only, sinergi-lab, NAT)](docs/images/gambar-l-2.png)

**Figure L.3.** Adapters of DebianServer (NAT and sinergi-lab)

![Adapters of DebianServer (NAT and sinergi-lab)](docs/images/gambar-l-3.png)

**Figure L.4.** Adapters of client-linux (NAT and sinergi-lab)

![Adapters of client-linux (NAT and sinergi-lab)](docs/images/gambar-l-4.png)

**Figure L.5.** Adapters of DebianOS (NAT and sinergi-lab)

![Adapters of DebianOS (NAT and sinergi-lab)](docs/images/gambar-l-5.png)


### Task 1: IPtables stateful firewall

**Figure 1.1.** Rollback timer cancelled and IPv4/IPv6 rules saved

![Rollback timer cancelled and IPv4/IPv6 rules saved](docs/images/gambar-1-1.png)

**Figure 1.2.** INPUT chain with DROP policy and 16 rules

![INPUT chain with DROP policy and 16 rules](docs/images/gambar-1-2.png)


### Task 2: Fail2ban as IPS

**Figure 2.1.** sshd jail active and reading /var/log/auth.log, no banned IP yet

![sshd jail active and reading /var/log/auth.log, no banned IP yet](docs/images/gambar-2-1.png)


### Task 3: MikroTik firewall and address list

**Figure 3.1a.** First part of the filter rules (dynamic hotspot rules)

![First part of the filter rules (dynamic hotspot rules)](docs/images/gambar-3-1a.png)

**Figure 3.1b.** Stateful rules, ICMP limit and port scanner rules

![Stateful rules, ICMP limit and port scanner rules](docs/images/gambar-3-1b.png)

**Figure 3.2a.** First part of the NAT rules

![First part of the NAT rules](docs/images/gambar-3-2a.png)

**Figure 3.2b.** Port forwarding, return rule and an empty address list

![Port forwarding, return rule and an empty address list](docs/images/gambar-3-2b.png)

**Figure 3.3a.** Temporary address added and router reachable by ping

![Temporary address added and router reachable by ping](docs/images/gambar-3-3a.png)

**Figure 3.3b.** Web server reachable through 192.168.137.2:8080

![Web server reachable through 192.168.137.2:8080](docs/images/gambar-3-3b.png)

**Figure 3.3c.** dst-nat and return masquerade counters increased to 4 packets

![dst-nat and return masquerade counters increased to 4 packets](docs/images/gambar-3-3c.png)

**Figure 3.3d.** Temporary address removed

![Temporary address removed](docs/images/gambar-3-3d.png)


### Nmap port scan

**Figure 4.1.** Nmap result against DebianServer (long OS guess line cropped)

![Nmap result against DebianServer (long OS guess line cropped)](docs/images/gambar-4-1.png)


### SSH brute force simulation

**Figure 4.2.** Failed logins until the connection is refused

![Failed logins until the connection is refused](docs/images/gambar-4-2.png)

**Figure 4.3.** 192.168.10.20 appears in the banned list

![192.168.10.20 appears in the banned list](docs/images/gambar-4-3.png)

**Figure 4.4.** Chain f2b-sshd rejects 192.168.10.20 with icmp-port-unreachable

![Chain f2b-sshd rejects 192.168.10.20 with icmp-port-unreachable](docs/images/gambar-4-4.png)


### Initial service audit

**Figure 5.1.** Initial SSH state with root login still allowed

![Initial SSH state with root login still allowed](docs/images/gambar-5-1.png)

**Figure 5.2.** Partitions, 975 MB swap and fstab

![Partitions, 975 MB swap and fstab](docs/images/gambar-5-2.png)


### SSH hardening

**Figure 6.1.** SSH configuration after hardening

![SSH configuration after hardening](docs/images/gambar-6-1.png)

**Figure 6.2.** User indra can log in while root is rejected

![User indra can log in while root is rejected](docs/images/gambar-6-2.png)


### HTTPS web server and HSTS

**Figure 6.3.** Apache syntax OK and gin.co.id virtual hosts active on ports 80 and 443

![Apache syntax OK and gin.co.id virtual hosts active on ports 80 and 443](docs/images/gambar-6-3.png)

**Figure 6.4.** 200 response with HSTS header and 301 redirect to https://server-core.gin.co.id/

![200 response with HSTS header and 301 redirect to https://server-core.gin.co.id/](docs/images/gambar-6-4.png)


### Port scanner detection on MikroTik

**Figure 7.1.** Router scan where 994 ports give no response

![Router scan where 994 ports give no response](docs/images/gambar-7-1.png)

**Figure 7.2.** 192.168.10.20 added to the port_scanners address list

![192.168.10.20 added to the port_scanners address list](docs/images/gambar-7-2.png)


### Mail server and webmail

**Figure 7.3.** Mail marked as sent and delivered to the staff2 Maildir

![Mail marked as sent and delivered to the staff2 Maildir](docs/images/gambar-7-3.png)

**Figure 7.4.** Test mail opened in Roundcube from DebianOS

![Test mail opened in Roundcube from DebianOS](docs/images/gambar-7-4.png)


### Squid proxy

**Figure 8.1.** Squid active and listening on port 3128

![Squid active and listening on port 3128](docs/images/gambar-8-1.png)

**Figure 8.2.** Port 3128 opened for the local network only

![Port 3128 opened for the local network only](docs/images/gambar-8-2.png)

**Figure 8.3.** example.com returns 200 and facebook.com returns 403

![example.com returns 200 and facebook.com returns 403](docs/images/gambar-8-3.png)

**Figure 8.4.** Access log records TCP_DENIED/403

![Access log records TCP_DENIED/403](docs/images/gambar-8-4.png)

**Figure 8.5.** First request TCP_MISS, second request TCP_MEM_HIT

![First request TCP_MISS, second request TCP_MEM_HIT](docs/images/gambar-8-5.png)


### DNS server

**Figure 9.1.** The gin.co.id zone passes the check and named listens on 192.168.10.10:53

![The gin.co.id zone passes the check and named listens on 192.168.10.10:53](docs/images/gambar-9-1.png)

**Figure 9.2.** Forward, reverse, MX and external domain tests from client-linux

![Forward, reverse, MX and external domain tests from client-linux](docs/images/gambar-9-2.png)


### Samba and NFS file sharing

**Figure 10.1.** Samba share with valid users and restricted NFS export

![Samba share with valid users and restricted NFS export](docs/images/gambar-10-1.png)

**Figure 10.2.** Anonymous access denied, staff1 and the NFS client succeed

![Anonymous access denied, staff1 and the NFS client succeed](docs/images/gambar-10-2.png)


### Disk quota

**Figure 11.1.** Writing stops with Disk quota exceeded at the 25 MB limit

![Writing stops with Disk quota exceeded at the 25 MB limit](docs/images/gambar-11-1.png)

**Figure 11.2.** Mount from fstab works and the staff1 quota still applies

![Mount from fstab works and the staff1 quota still applies](docs/images/gambar-11-2.png)


### DHCP reservation

**Figure 12.1.** DebianOS lease is still dynamic

![DebianOS lease is still dynamic](docs/images/gambar-12-1.png)

**Figure 12.2.** Lease made static without changing the address

![Lease made static without changing the address](docs/images/gambar-12-2.png)


### Monitoring: SNMPv3, syslog and Zabbix

**Figure 13.1.** snmpd listening on 192.168.10.10:161

![snmpd listening on 192.168.10.10:161](docs/images/gambar-13-1.png)

**Figure 13.2.** SNMPv3 works while SNMPv2c gets no answer

![SNMPv3 works while SNMPv2c gets no answer](docs/images/gambar-13-2.png)

**Figure 14.1.** Router log recorded on the server

![Router log recorded on the server](docs/images/gambar-14-1.png)

**Figure 15.1.** Zabbix 7.0 dashboard

![Zabbix 7.0 dashboard](docs/images/gambar-15-1.png)

**Figure 16.1.** zabbix-agent2 active and listening on port 10050

![zabbix-agent2 active and listening on port 10050](docs/images/gambar-16-1.png)

**Figure 16.2.** ZBX indicator of the Zabbix server host is green

![ZBX indicator of the Zabbix server host is green](docs/images/gambar-16-2.png)


### RADIUS and captive portal

**Figure 17.1.** FreeRADIUS configuration valid and service active

![FreeRADIUS configuration valid and service active](docs/images/gambar-17-1.png)

**Figure 17.2a.** Before the fix, the router RADIUS entry pointed to 192.168.20.10

![Before the fix, the router RADIUS entry pointed to 192.168.20.10](docs/images/gambar-17-2a.png)

**Figure 17.2b.** RADIUS pointed to the server and enabled for hotspot

![RADIUS pointed to the server and enabled for hotspot](docs/images/gambar-17-2b.png)

**Figure 17.2c.** Message-Authenticator attribute added to the reply

![Message-Authenticator attribute added to the reply](docs/images/gambar-17-2c.png)

**Figure 17.3.** t14user logs in through the captive portal

![t14user logs in through the captive portal](docs/images/gambar-17-3.png)

**Figure 17.4.** t14user session flagged R (RADIUS)

![t14user session flagged R (RADIUS)](docs/images/gambar-17-4.png)


### 802.1X authentication test (PEAP-MSCHAPv2)

**Figure 18.1.** PEAP authentication with the correct password returns SUCCESS

![PEAP authentication with the correct password returns SUCCESS](docs/images/gambar-18-1.png)

**Figure 18.2.** Wrong password is rejected with FAILURE

![Wrong password is rejected with FAILURE](docs/images/gambar-18-2.png)


### LDAP and domain join

**Figure 19.1.** t14ldap entry found under dc=gin,dc=co,dc=id over StartTLS

![t14ldap entry found under dc=gin,dc=co,dc=id over StartTLS](docs/images/gambar-19-1.png)

**Figure 19.2.** LDAP user recognised and able to log in on client-linux

![LDAP user recognised and able to log in on client-linux](docs/images/gambar-19-2.png)


### Inter-VLAN isolation

**Figure 20.1.** Access from the Guest VLAN to the server fails 100 percent

![Access from the Guest VLAN to the server fails 100 percent](docs/images/gambar-20-1.png)

**Figure 20.2.** Guest to Corp drop counter and the DHCP server of each VLAN

![Guest to Corp drop counter and the DHCP server of each VLAN](docs/images/gambar-20-2.png)


### Limited access from the Guest VLAN to the server

**Figure 21.1.** From VLAN 30, web returns 200 and DNS answers

![From VLAN 30, web returns 200 and DNS answers](docs/images/gambar-21-1.png)

**Figure 21.2.** T14-XVLAN counters increase and the Guest drop rules remain

![T14-XVLAN counters increase and the Guest drop rules remain](docs/images/gambar-21-2.png)


### Domain migration to gin.co.id

**Figure 22.1.** The server full hostname is server-core.gin.co.id

![The server full hostname is server-core.gin.co.id](docs/images/gambar-22-1.png)

**Figure 22.2.** DNS, certificate and HTTPS response now use gin.co.id

![DNS, certificate and HTTPS response now use gin.co.id](docs/images/gambar-22-2.png)


### Final verification

**Figure 23.1.** All service ports open and DNS answers

![All service ports open and DNS answers](docs/images/gambar-23-1.png)

**Figure 23.2.** Final INPUT rules with DROP policy

![Final INPUT rules with DROP policy](docs/images/gambar-23-2.png)

**Figure 24.1.** Main services enabled and active

![Main services enabled and active](docs/images/gambar-24-1.png)


### Failover simulation: service down

**Figure 25.1.** Apache stopped

![Apache stopped](docs/images/gambar-25-1.png)

**Figure 25.2.** Client detects that the web is down

![Client detects that the web is down](docs/images/gambar-25-2.png)

**Figure 25.3.** Log checked and the service started again

![Log checked and the service started again](docs/images/gambar-25-3.png)

**Figure 25.4.** Web responds with 200 again

![Web responds with 200 again](docs/images/gambar-25-4.png)

**Figure 25.5.** DNS query is refused while named is stopped

![DNS query is refused while named is stopped](docs/images/gambar-25-5.png)

**Figure 25.6.** systemd log records the stop and start times

![systemd log records the stop and start times](docs/images/gambar-25-6.png)

**Figure 25.7.** DNS answers again after named is running

![DNS answers again after named is running](docs/images/gambar-25-7.png)

