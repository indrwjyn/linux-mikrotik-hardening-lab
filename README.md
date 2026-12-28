🇮🇩 Bahasa Indonesia | [🇬🇧 English](README.en.md)

# Hardening Jaringan Linux dan MikroTik

Lab proyek akhir Administrasi Jaringan Komputer. Isinya pengamanan server Debian dan router MikroTik di VirtualBox: firewall stateful, Fail2ban, isolasi VLAN, dan integrasi 11 layanan. Semua hasil dibuktikan lewat pengujian dari sisi klien.

Konfigurasi utama ada di [configs/](configs/README.md).

## Topologi

![Topologi jaringan terintegrasi](docs/images/topologi.png)

Sumber diagram: [topologi.drawio](docs/topologi.drawio)

## Perangkat

| VM | Peran | Alamat |
|---|---|---|
| MikrotikRouterOS | Router, firewall, NAT, hotspot | 192.168.10.1, 192.168.20.1, 192.168.30.1 |
| DebianServer | Server layanan | 192.168.10.10 |
| client-linux | Klien admin dan penguji | 192.168.10.20 |
| DebianOS | Klien GUI dan Guest | 192.168.10.50, 192.168.30.199 |

Semua alamat adalah IP privat lab virtual. Domain lab adalah `gin.co.id` dengan hostname server `server-core.gin.co.id`.

## Status layanan

| No | Layanan | Status |
|---|---|---|
| 1 | OS, partisi, swap, kuota | Teruji |
| 2 | SSH hardening | Teruji, login password masih aktif |
| 3 | DHCP | Sebagian, tanpa relay |
| 4 | DNS forward dan reverse | Teruji |
| 5 | Samba, NFS, LDAP | Sebagian, Samba/NFS belum memakai akun LDAP |
| 6 | Web HTTPS dan HSTS | Teruji, sertifikat self-signed |
| 7 | Mail dan webmail | Teruji |
| 8 | Proxy Squid | Cache teruji, belum transparan |
| 9 | RADIUS dan 802.1X | PEAP diuji tanpa access point fisik dan CAPsMAN |
| 10 | Monitoring dan syslog | Teruji |
| 11 | Firewall hardening | Teruji |

## Dokumentasi

- [Langkah konfigurasi](docs/LANGKAH.md)

## Keterbatasan

Transparent proxy, DHCP relay, integrasi LDAP untuk Samba/NFS, CAPsMAN, dan 802.1X pada access point fisik belum dikerjakan. Sertifikat yang dipakai masih self-signed. Konfigurasi ini untuk belajar, bukan untuk produksi.

## Galeri bukti

### Topologi dan Lingkungan Lab

**Gambar L.2.** Adapter MikrotikRouterOS (Host-only, sinergi-lab, NAT)

![Adapter MikrotikRouterOS (Host-only, sinergi-lab, NAT)](docs/images/gambar-l-2.png)

**Gambar L.3.** Adapter DebianServer (NAT dan sinergi-lab)

![Adapter DebianServer (NAT dan sinergi-lab)](docs/images/gambar-l-3.png)

**Gambar L.4.** Adapter client-linux (NAT dan sinergi-lab)

![Adapter client-linux (NAT dan sinergi-lab)](docs/images/gambar-l-4.png)

**Gambar L.5.** Adapter DebianOS (NAT dan sinergi-lab)

![Adapter DebianOS (NAT dan sinergi-lab)](docs/images/gambar-l-5.png)


### Tugas 1: Stateful Firewall IPtables

**Gambar 1.1.** Timer rollback dibatalkan dan aturan IPv4 serta IPv6 disimpan

![Timer rollback dibatalkan dan aturan IPv4 serta IPv6 disimpan](docs/images/gambar-1-1.png)

**Gambar 1.2.** Chain INPUT dengan policy DROP dan 16 aturan

![Chain INPUT dengan policy DROP dan 16 aturan](docs/images/gambar-1-2.png)


### Tugas 2: Fail2ban sebagai IPS

**Gambar 2.1.** Jail sshd aktif, membaca /var/log/auth.log, belum ada IP diblokir

![Jail sshd aktif, membaca /var/log/auth.log, belum ada IP diblokir](docs/images/gambar-2-1.png)


### Tugas 3: Firewall dan Address List MikroTik

**Gambar 3.1a.** Aturan filter bagian awal (aturan dinamis hotspot)

![Aturan filter bagian awal (aturan dinamis hotspot)](docs/images/gambar-3-1a.png)

**Gambar 3.1b.** Aturan stateful, pembatasan ICMP, dan port scanner

![Aturan stateful, pembatasan ICMP, dan port scanner](docs/images/gambar-3-1b.png)

**Gambar 3.2a.** Aturan NAT bagian awal

![Aturan NAT bagian awal](docs/images/gambar-3-2a.png)

**Gambar 3.2b.** Port forwarding, aturan balasan, dan address-list yang masih kosong

![Port forwarding, aturan balasan, dan address-list yang masih kosong](docs/images/gambar-3-2b.png)

**Gambar 3.3a.** Alamat sementara ditambahkan dan ping ke router berhasil

![Alamat sementara ditambahkan dan ping ke router berhasil](docs/images/gambar-3-3a.png)

**Gambar 3.3b.** Web server terbuka lewat 192.168.137.2:8080

![Web server terbuka lewat 192.168.137.2:8080](docs/images/gambar-3-3b.png)

**Gambar 3.3c.** Counter dst-nat dan masquerade balasan bertambah menjadi 4 paket

![Counter dst-nat dan masquerade balasan bertambah menjadi 4 paket](docs/images/gambar-3-3c.png)

**Gambar 3.3d.** Alamat sementara dihapus kembali

![Alamat sementara dihapus kembali](docs/images/gambar-3-3d.png)


### Pemindaian Port dengan Nmap

**Gambar 4.1.** Hasil Nmap terhadap DebianServer (baris tebakan OS yang panjang terpotong)

![Hasil Nmap terhadap DebianServer (baris tebakan OS yang panjang terpotong)](docs/images/gambar-4-1.png)


### Simulasi Brute Force SSH

**Gambar 4.2.** Percobaan login gagal sampai koneksi ditolak (Connection refused)

![Percobaan login gagal sampai koneksi ditolak (Connection refused)](docs/images/gambar-4-2.png)

**Gambar 4.3.** IP 192.168.10.20 masuk daftar banned

![IP 192.168.10.20 masuk daftar banned](docs/images/gambar-4-3.png)

**Gambar 4.4.** Chain f2b-sshd menolak 192.168.10.20 dengan icmp-port-unreachable

![Chain f2b-sshd menolak 192.168.10.20 dengan icmp-port-unreachable](docs/images/gambar-4-4.png)


### Audit Awal Layanan

**Gambar 5.1.** Kondisi awal SSH, root login masih diizinkan

![Kondisi awal SSH, root login masih diizinkan](docs/images/gambar-5-1.png)

**Gambar 5.2.** Partisi, swap 975 MB, dan isi fstab

![Partisi, swap 975 MB, dan isi fstab](docs/images/gambar-5-2.png)


### SSH Hardening

**Gambar 6.1.** Konfigurasi SSH setelah diperketat

![Konfigurasi SSH setelah diperketat](docs/images/gambar-6-1.png)

**Gambar 6.2.** User indra berhasil login, sedangkan root ditolak

![User indra berhasil login, sedangkan root ditolak](docs/images/gambar-6-2.png)


### Web Server HTTPS dan HSTS

**Gambar 6.3.** Sintaks Apache benar dan virtual host gin.co.id aktif di port 80 dan 443

![Sintaks Apache benar dan virtual host gin.co.id aktif di port 80 dan 443](docs/images/gambar-6-3.png)

**Gambar 6.4.** Respons 200 dengan header HSTS dan redirect 301 ke https://server-core.gin.co.id/

![Respons 200 dengan header HSTS dan redirect 301 ke https://server-core.gin.co.id/](docs/images/gambar-6-4.png)


### Deteksi Port Scanner pada MikroTik

**Gambar 7.1.** Scan ke router, 994 port tidak memberi balasan

![Scan ke router, 994 port tidak memberi balasan](docs/images/gambar-7-1.png)

**Gambar 7.2.** IP 192.168.10.20 masuk address-list port_scanners

![IP 192.168.10.20 masuk address-list port_scanners](docs/images/gambar-7-2.png)


### Mail Server dan Webmail

**Gambar 7.3.** Email berstatus sent dan masuk ke Maildir staff2

![Email berstatus sent dan masuk ke Maildir staff2](docs/images/gambar-7-3.png)

**Gambar 7.4.** Email uji terbaca di Roundcube dari DebianOS

![Email uji terbaca di Roundcube dari DebianOS](docs/images/gambar-7-4.png)


### Proxy Squid

**Gambar 8.1.** Squid aktif dan mendengarkan port 3128

![Squid aktif dan mendengarkan port 3128](docs/images/gambar-8-1.png)

**Gambar 8.2.** Port 3128 dibuka hanya untuk jaringan lokal

![Port 3128 dibuka hanya untuk jaringan lokal](docs/images/gambar-8-2.png)

**Gambar 8.3.** example.com mendapat 200, facebook.com mendapat 403

![example.com mendapat 200, facebook.com mendapat 403](docs/images/gambar-8-3.png)

**Gambar 8.4.** Log akses mencatat TCP_DENIED/403

![Log akses mencatat TCP_DENIED/403](docs/images/gambar-8-4.png)

**Gambar 8.5.** Permintaan pertama TCP_MISS dan permintaan kedua TCP_MEM_HIT

![Permintaan pertama TCP_MISS dan permintaan kedua TCP_MEM_HIT](docs/images/gambar-8-5.png)


### DNS Server

**Gambar 9.1.** Zona gin.co.id lolos pemeriksaan dan named mendengarkan di 192.168.10.10:53

![Zona gin.co.id lolos pemeriksaan dan named mendengarkan di 192.168.10.10:53](docs/images/gambar-9-1.png)

**Gambar 9.2.** Uji forward, reverse, MX, dan domain luar dari client-linux

![Uji forward, reverse, MX, dan domain luar dari client-linux](docs/images/gambar-9-2.png)


### File Sharing Samba dan NFS

**Gambar 10.1.** Share Samba memakai valid users dan ekspor NFS dibatasi

![Share Samba memakai valid users dan ekspor NFS dibatasi](docs/images/gambar-10-1.png)

**Gambar 10.2.** Akses tanpa password ditolak, staff1 dan klien NFS berhasil

![Akses tanpa password ditolak, staff1 dan klien NFS berhasil](docs/images/gambar-10-2.png)


### Kuota Disk

**Gambar 11.1.** Penulisan berhenti dengan Disk quota exceeded pada batas 25 MB

![Penulisan berhenti dengan Disk quota exceeded pada batas 25 MB](docs/images/gambar-11-1.png)

**Gambar 11.2.** Mount dari fstab berhasil dan batas kuota staff1 tetap berlaku

![Mount dari fstab berhasil dan batas kuota staff1 tetap berlaku](docs/images/gambar-11-2.png)


### Reservasi DHCP

**Gambar 12.1.** Lease DebianOS masih dinamis

![Lease DebianOS masih dinamis](docs/images/gambar-12-1.png)

**Gambar 12.2.** Lease dijadikan statis tanpa mengubah alamat

![Lease dijadikan statis tanpa mengubah alamat](docs/images/gambar-12-2.png)


### Monitoring: SNMPv3, Syslog, dan Zabbix

**Gambar 13.1.** snmpd mendengarkan di 192.168.10.10:161

![snmpd mendengarkan di 192.168.10.10:161](docs/images/gambar-13-1.png)

**Gambar 13.2.** SNMPv3 berhasil, sedangkan SNMPv2c tidak dijawab

![SNMPv3 berhasil, sedangkan SNMPv2c tidak dijawab](docs/images/gambar-13-2.png)

**Gambar 14.1.** Log dari router tercatat di server

![Log dari router tercatat di server](docs/images/gambar-14-1.png)

**Gambar 15.1.** Dasbor Zabbix 7.0

![Dasbor Zabbix 7.0](docs/images/gambar-15-1.png)

**Gambar 16.1.** zabbix-agent2 aktif dan mendengarkan di port 10050

![zabbix-agent2 aktif dan mendengarkan di port 10050](docs/images/gambar-16-1.png)

**Gambar 16.2.** Indikator ZBX pada host Zabbix server sudah hijau

![Indikator ZBX pada host Zabbix server sudah hijau](docs/images/gambar-16-2.png)


### RADIUS dan Captive Portal

**Gambar 17.1.** Konfigurasi FreeRADIUS valid dan layanan aktif

![Konfigurasi FreeRADIUS valid dan layanan aktif](docs/images/gambar-17-1.png)

**Gambar 17.2a.** Sebelum diperbaiki, RADIUS router menunjuk 192.168.20.10

![Sebelum diperbaiki, RADIUS router menunjuk 192.168.20.10](docs/images/gambar-17-2a.png)

**Gambar 17.2b.** RADIUS diarahkan ke server dan dipakai untuk hotspot

![RADIUS diarahkan ke server dan dipakai untuk hotspot](docs/images/gambar-17-2b.png)

**Gambar 17.2c.** Atribut Message-Authenticator ditambahkan pada balasan

![Atribut Message-Authenticator ditambahkan pada balasan](docs/images/gambar-17-2c.png)

**Gambar 17.3.** Login t14user lewat captive portal berhasil

![Login t14user lewat captive portal berhasil](docs/images/gambar-17-3.png)

**Gambar 17.4.** Sesi t14user berflag R (RADIUS)

![Sesi t14user berflag R (RADIUS)](docs/images/gambar-17-4.png)


### Uji Autentikasi 802.1X (PEAP-MSCHAPv2)

**Gambar 18.1.** Autentikasi PEAP dengan password benar menghasilkan SUCCESS

![Autentikasi PEAP dengan password benar menghasilkan SUCCESS](docs/images/gambar-18-1.png)

**Gambar 18.2.** Password salah ditolak dengan hasil FAILURE

![Password salah ditolak dengan hasil FAILURE](docs/images/gambar-18-2.png)


### LDAP dan Domain Join

**Gambar 19.1.** Entri t14ldap ditemukan pada suffix dc=gin,dc=co,dc=id lewat StartTLS

![Entri t14ldap ditemukan pada suffix dc=gin,dc=co,dc=id lewat StartTLS](docs/images/gambar-19-1.png)

**Gambar 19.2.** User LDAP dikenali dan berhasil login di client-linux

![User LDAP dikenali dan berhasil login di client-linux](docs/images/gambar-19-2.png)


### Isolasi Antar VLAN

**Gambar 20.1.** Akses dari VLAN Guest ke server gagal 100 persen

![Akses dari VLAN Guest ke server gagal 100 persen](docs/images/gambar-20-1.png)

**Gambar 20.2.** Counter drop Guest ke Corp dan DHCP server tiap VLAN

![Counter drop Guest ke Corp dan DHCP server tiap VLAN](docs/images/gambar-20-2.png)


### Akses Terbatas dari VLAN Guest ke Server

**Gambar 21.1.** Dari VLAN 30, web merespons 200 dan DNS menjawab

![Dari VLAN 30, web merespons 200 dan DNS menjawab](docs/images/gambar-21-1.png)

**Gambar 21.2.** Counter aturan T14-XVLAN naik dan aturan drop Guest tetap ada

![Counter aturan T14-XVLAN naik dan aturan drop Guest tetap ada](docs/images/gambar-21-2.png)


### Penyesuaian Domain ke gin.co.id

**Gambar 22.1.** Hostname lengkap server sudah server-core.gin.co.id

![Hostname lengkap server sudah server-core.gin.co.id](docs/images/gambar-22-1.png)

**Gambar 22.2.** DNS, sertifikat, dan respons HTTPS sudah memakai gin.co.id

![DNS, sertifikat, dan respons HTTPS sudah memakai gin.co.id](docs/images/gambar-22-2.png)


### Verifikasi Akhir

**Gambar 23.1.** Semua port layanan open dan DNS menjawab

![Semua port layanan open dan DNS menjawab](docs/images/gambar-23-1.png)

**Gambar 23.2.** Aturan INPUT final dengan policy DROP

![Aturan INPUT final dengan policy DROP](docs/images/gambar-23-2.png)

**Gambar 24.1.** Layanan utama berstatus enabled dan active

![Layanan utama berstatus enabled dan active](docs/images/gambar-24-1.png)


### Simulasi Failover: layanan berhenti

**Gambar 25.1.** Apache dihentikan

![Apache dihentikan](docs/images/gambar-25-1.png)

**Gambar 25.2.** Klien mendeteksi web mati

![Klien mendeteksi web mati](docs/images/gambar-25-2.png)

**Gambar 25.3.** Log diperiksa dan layanan dijalankan kembali

![Log diperiksa dan layanan dijalankan kembali](docs/images/gambar-25-3.png)

**Gambar 25.4.** Web kembali merespons 200

![Web kembali merespons 200](docs/images/gambar-25-4.png)

**Gambar 25.5.** Permintaan DNS ditolak (connection refused) saat named berhenti

![Permintaan DNS ditolak (connection refused) saat named berhenti](docs/images/gambar-25-5.png)

**Gambar 25.6.** Log systemd mencatat waktu berhenti dan menyala

![Log systemd mencatat waktu berhenti dan menyala](docs/images/gambar-25-6.png)

**Gambar 25.7.** DNS kembali menjawab setelah named berjalan

![DNS kembali menjawab setelah named berjalan](docs/images/gambar-25-7.png)

