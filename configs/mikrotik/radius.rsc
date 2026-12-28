# Ganti <SECRET> dengan shared secret milikmu.
/radius set [find] address=192.168.10.10 src-address=192.168.10.1 service=wireless,hotspot timeout=3s secret=<SECRET>
/ip hotspot profile set [find name=hsprof1] use-radius=yes
