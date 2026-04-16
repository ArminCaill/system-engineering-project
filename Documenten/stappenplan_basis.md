# Stappenplan basis iteratie

## Installatie kabels

poorten patchpanel:

- 6 = switch
- 7 = router 1
- 8 = router 2
- 9 = proxy
- 10 = server-vlan (linux)
- 11 = tftp
- 12 = win server
- 13 = win client

## IP-adres geven aan router en switch

### Router

- checken van start-config: `show start` + `show run` (anders zie 'switch wipen')
- `int g0/0/1`
- `ip add 192.168.101.233 255.255.255.248`
- `no shut`
- `int g0/0/0`
- `ip add 192.168.101.253 255.255.255.252`
- `no shut`
- `ip tftp source-interface g0/0/1` (in config)
- controle: `show ip interface brief`

- dhcp: int g0/0/1.11, ip helper-address 192.168.101.195 (in config pt geplaatst)

### Switch

- `show vlan brief`
- `int vlan 1`
- `ip add 192.168.101.234 255.255.255.248`
- `no shut`

## TFTP-server opzetten

- kabel op patchpanel!!
- tftp VM in brigded mode zetten (in virtualbox)
- correcte NIC aansluiten!!
- wifi afzetten!!
- vagrant up tftp
- DGW instellen (.238) na het kopiëren van configfile, niet ervoor!!
- ping 192.168.101.233 (controle connectie router)
- kopieer beide configfiles naar /var/lib/tftpboot
  - sudo cp * /var/lib/tftpboot

- copy tftp run: 192.168.101.235, S1_startup-config.txt/R1_IT2_startup-config.txt/R2_IT2_startup-config.txt

- namen aanpassen van vlan's op switch (vlan 11, name workstations; vlan 13, name DMZ; vlan 42, name servers)

Controle:

- show ip int brief
- show ip route

## Extra

### Config-files naar tftp overzetten

- copy run tftp, ip-adres tftp ingeven, R1_IT2_startup-config.txt
- copy run tftp, ip-adres tftp ingeven, S1_startup-config.txt

### Default gateway wipen

- show ip route
- sudo ip route delete default via 10.0.2.2
- ip route add 0.0.0.0/0 via 192.168.101.238

### Switch wipen

- dir flash:
- delete flash:vlan.dat
- write erase
- reload

### Default gateway servers toevoegen

- sudo nmtui (DGW: .238)

### Selinux checken (enforcing)

- getenforce
- setenforce enforcing
