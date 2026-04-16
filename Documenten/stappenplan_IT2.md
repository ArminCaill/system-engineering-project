# Stappenplan iteratie 2

## Todo

- parking vlan aanmaken switch (ok)
- dhcp commando op router (ok)
- R1 configfile checken!! ip nat inside en redundante router (ok)
- R2: dhcp aanpassen naar vast ip-adres (ok)

## NAT

### Basisopstelling

- `int g0/0/0`
- `description Verbinding met leslokaalnetwerk`
- `ip address dhcp` (niet meer nodig)
- `ip address 172.22.200.1 255.255.0.0` (op router 1)
- `ip address 172.22.200.101 255.255.0.0` (op router 2)
- `ip nat outside`

`ip nat inside` op iedere subinterface instellen !!

config:

- `ip nat inside source list 1 interface GigabitEthernet0/0/0 overload`
- `access-list 1 permit 192.168.101.0 0.0.0.255`

### Port-forwarding

config:

- `ip access-list extended ALLOW_HTTP_HTTPS`
- `permit tcp any host 172.22.200.1/101 eq 80`
- `permit tcp any host 172.22.200.1/101 eq 443`

- `ip nat inside source static tcp 192.168.101.225 80 172.22.200.1/101 80 extendable`
- `ip nat inside source static tcp 192.168.101.225 443 172.22.200.1/101 443 extendable`

- `int g0/0/0`
- `ip access-group ALLOW_HTTP_HTTPS in`

### Controle

- `show access-lists`
- `show ip nat translations`
- `show ip nat statistics`

## ACL's

PROXY
IN

```ios
access-list 101 permit tcp any host 192.168.101.225 eq 80
access-list 101 permit tcp any host 192.168.101.225 eq 443
access-list 101 deny ip any any
```

PROXY
OUT

```ios
access-list 102 permit tcp host 192.168.101.225 any established
access-list 102 deny ip any any
```

TFTP IN

```ios
access-list 101 permit udp any host 192.168.101.235 eq tftp
access-list 101 deny ip any any
```

TFTP OUT

```ios
access-list 102 permit ip host 192.168.101.235 any
```

WINDOWS IN

```ios
access-list 101 permit tcp any host 192.168.101.295
access-list 101 permit udp any host 192.168.101.295
access-list 101 deny ip any any
```

WINDOWS OUT

```ios
access-list 102 permit tcp host 192.168.101.295 any established
access-list 102 permit udp host 192.168.101.295 any
access-list 102 deny ip any any
```

- `ip access-list extended ICMP-ALLOW`
- `permit icmp any any echo`
- `permit icmp any any echo-reply`

```ios
access-list 101 permit ip 192.168.101.0 0.0.0.127 192.168.101.192 0.0.0.15   ! Toegang tussen Windows hosts en servers
access-list 101 permit ip 192.168.101.192 0.0.0.15 192.168.101.0 0.0.0.127   ! Terugverkeer van servers naar Windows hosts
access-list 101 permit tcp 192.168.101.192 0.0.0.15 192.168.101.224 0.0.0.7 eq 80   ! Toegang van webserver naar proxy (poort 80)
access-list 101 permit tcp 192.168.101.224 0.0.0.7 192.168.101.192 0.0.0.15 eq 443   ! Terugverkeer van proxy naar webserver (poort 443)
access-list 101 permit tcp 192.168.101.224 0.0.0.7 192.168.101.192 0.0.0.15 eq 3066   ! Toegang van database server naar Windows servers (poort 3066)
access-list 101 permit tcp 192.168.101.192 0.0.0.15 192.168.101.224 0.0.0.7 eq 3066   ! Terugverkeer van Windows servers naar database server (poort 3066)
access-list 101 permit ip 192.168.101.232 0.0.0.7 192.168.101.192 0.0.0.15   ! Toegang van management VLAN naar Windows servers
access-list 101 permit ip 192.168.101.192 0.0.0.15 192.168.101.232 0.0.0.7   ! Terugverkeer van Windows servers naar management VLAN
access-list 101 deny ip any any   ! Standaard alles weigeren behalve wat expliciet is toegestaan hierboven

interface GigabitEthernet0/1   ! Doe voor alle subnets van G0/1
description Verbinding met de subnetten
ip access-group 101 in
```

## HSRP

R1:

- subinterfaces van g0/0/1 (LAN-interface)
- standby 1 ip (hoogste adres beschikbaar)
- standby 1 priority 150 (actieve router instellen)
- standby 1 preempt
- default gateway adres veranderen voor end devices en switches (naar virtueel routeradres)

### Controle

`show standby brief`

## Reverse proxy hardening

`sudo nmap -sV 192.168.101.225`

`sudo nano /etc/nginx/nginx.conf`

```bash
server {
    listen 80;
    server_name _;
    # Andere configuratie-opties...

    proxy_hide_header Server;
}

```

`sudo systemctl restart nginx`

## Extra

### Trunk description

- `int g0/0/1`
- `description trunk link tussen router en switch`
