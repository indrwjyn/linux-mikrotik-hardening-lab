# Filter, NAT, dan akses VLAN Guest. Sesuaikan interface dan alamat sebelum diimport.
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

/ip firewall nat add chain=dstnat in-interface=vlan30-guest dst-address=192.168.30.1 protocol=tcp dst-port=8443 action=dst-nat to-addresses=192.168.10.10 to-ports=443 comment="T14-XVLAN web"
/ip firewall nat add chain=dstnat in-interface=vlan30-guest dst-address=192.168.30.1 protocol=udp dst-port=5353 action=dst-nat to-addresses=192.168.10.10 to-ports=53 comment="T14-XVLAN dns"
/ip firewall nat add chain=srcnat src-address=192.168.30.0/24 dst-address=192.168.10.10 action=masquerade comment="T14-XVLAN snat"
/ip firewall filter add chain=forward in-interface=vlan30-guest dst-address=192.168.10.10 connection-nat-state=dstnat action=accept comment="T14-XVLAN allow" place-before=[:pick [find where chain=forward action=drop dynamic=no] 0]
