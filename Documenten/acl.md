# Access control lists

## Define Standard ACLs for Management Access

Restrict management access to only the management VLAN (VLAN 1).

```ios
! Access to the management VLAN (VLAN 1)
access-list 10 permit 192.168.101.232 0.0.0.7
access-list 10 deny any
```

Apply this ACL to the VTY lines to restrict remote management access:

```ios
line vty 0 4
 access-class 10 in
 exit
```

## Create Named ACL for ICMP Traffic

```ios
ip access-list extended ICMP-ALLOW
 permit icmp any any echo
 permit icmp any any echo-reply
```

## Define Extended ACLs for Inter-VLAN Traffic

```ios
! ACL for Workstations (VLAN 11)
access-list 101 permit ip 192.168.101.0 0.0.0.127 any
access-list 101 deny ip any 192.168.101.192 0.0.0.15
access-list 101 deny ip any 192.168.101.224 0.0.0.7
access-list 101 permit ip any any

! ACL for Reverse Proxy Server (VLAN 13)
access-list 102 permit ip 192.168.101.224 0.0.0.7 192.168.101.192 0.0.0.15
access-list 102 deny ip 192.168.101.224 0.0.0.7 any
access-list 102 permit ip any any

! ACL for Servers (VLAN 42)
access-list 103 permit ip 192.168.101.192 0.0.0.15 192.168.101.0 0.0.0.127
access-list 103 permit ip 192.168.101.192 0.0.0.15 192.168.101.224 0.0.0.7
access-list 103 deny ip 192.168.101.192 0.0.0.15 any
access-list 103 permit ip any any

! ACL for Management (VLAN 1)
access-list 104 permit ip 192.168.101.232 0.0.0.7 any
access-list 104 deny ip any any
```

## Apply ACLs to VLAN Interfaces

```ios
interface g0/0/1.11
 ip access-group ICMP-ALLOW in
 ip access-group 101 in

interface g0/0/1.13
 ip access-group ICMP-ALLOW in
 ip access-group 102 in

interface g0/0/1.42
 ip access-group ICMP-ALLOW in
 ip access-group 103 in

interface g0/0/1.1
 ip access-group ICMP-ALLOW in
 ip access-group 104 in
```
