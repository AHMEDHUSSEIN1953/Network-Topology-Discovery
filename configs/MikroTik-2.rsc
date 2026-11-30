# 2026-11-04 23:03:51 by RouterOS 7.24.6
# system id = Dkfz4wwnnIE
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no
set [ find default-name=ether2 ] disable-running-check=no
set [ find default-name=ether3 ] disable-running-check=no
set [ find default-name=ether4 ] disable-running-check=no
set [ find default-name=ether5 ] disable-running-check=no
/routing ospf instance
add name=ospf-v2 router-id=10.0.12.2
/routing ospf area
add instance=ospf-v2 name=backbone
/snmp community
set [ find default=yes ] read-access=no
# SNMP community omitted from public export; configure a private read-only value locally.
/ip neighbor discovery-settings
set discover-interface-list=all
/ip address
add address=10.0.12.2/30 interface=ether1 network=10.0.12.0
add address=10.0.24.1/30 interface=ether2 network=10.0.24.0
add address=192.168.110.1/24 interface=ether3 network=192.168.110.0
/ip dhcp-client
add interface=ether1 name=client1
/routing ospf interface-template
add area=backbone networks=10.0.12.0/30
add area=backbone networks=10.0.24.0/30
add area=backbone networks=192.168.110.0/24 passive
/snmp
set enabled=yes
/system identity
set name=MikroTik-2
