# Windows Server 2022 Installation Guide
In deze 'guide' wordt uitgelegd hoe je stap voor stap een Windows Server 2022 CLI via VboxManage en scripts kan opstellen voor het project SEP.
# Host PC
## VM aanmaken
### Navigeer naar de VboxManage map
```
cd C:\Program Files\Oracle\VirtualBox\
```
### VboxManage script uitvoeren
```
VBoxManage createvm --name "WindowsServer2022" --ostype "Windows2016_64" --register
VBoxManage modifyvm "WindowsServer2022" --memory 2048 --nic1 nat
VBoxManage createhd --filename "C:\Users\louis\VirtualBox VMs\WindowsServer2022\WindowsServer2022.vdi" --size 20480
VBoxManage storagectl "WindowsServer2022" --name "SATA Controller" --add sata --controller IntelAhci
VBoxManage storageattach "WindowsServer2022" --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium "C:\Users\louis\VirtualBox VMs\WindowsServer2022\WindowsServer2022.vdi"
VBoxManage modifyvm "WindowsServer2022" --boot1 dvd --boot2 disk --boot3 none --boot4 none
VBoxManage storageattach "WindowsServer2022" --storagectl "SATA Controller" --port 1 --device 0 --type dvddrive --medium "C:\Users\louis\Downloads\en-us_windows_server_2022_x64_dvd_620d7eac.iso"
```
###
Product Key om windows server 2022 te activeren:
```
TBQY8-VNJ6B-VHP2Q-CTH4M-WHX7J
```
### Mapje scripts kopiëren naar Windows Server
 ```
VBoxManage guestcontrol "WindowsServer2022" copyto "C:\Users\louis\VirtualBox VMs\Scripts" "C:\Documents" --username Administrator --password Root123
 ```
# Windows Server
Doorloop de installatie van de windows server zoals gewoonlijk. Stel ook volgende gebruikersnaam en wachtwoord in:
- User = Administrator
- Password = Root123
## VboxGuestadditions
### VBoxGuestadditions CD toevoegen
Insert de guest additions via de gewoonlijke manier: Insert > insert VBoxGuestAdditions CD
### VboxGuestAdditions installeren
```
cd D:\
```
```
.\VboxWindowsAdditions.exe
```
### Timout tijd verlengen
```
Get-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\" -Name "WaitToKillServiceTimeout" -Value 9999999 -PropertyType DWORD -Force
```
## Installatie nodige tools

### AD DS installeren
```
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
```
### DC maken van server
```
Install-ADDSForest -DomainName "ad.go1-agilenet.internal" -DomainMode Win2012R2 -ForestMode Win2012R2 -InstallDns
```
De server moet heropgestart worden
### DNS-server installeren
```
Install-WindowsFeature DNS -IncludeManagementTools
```
### IP-adres instellen
Stel volgende netwerkinstellingen in (cijfer 8 in het ``` Sconfig ``` menu): 
```
IP-adres:        192.168.101.195
Subnetmask:      255.255.255.240
Default gateway: 192.168.101.206 
```
### Automatische updates uitschakelen
Schakel de automatische updates uit zodat de machine steeds optimaal en zo snel mogelijk kan opstarten (cijfer 5 in het ``` Sconfig ``` menu):
# Windows Server Script
De scripts bevinden zich in volgende map:
```
cd C:\Documents
.\SEP_Ultimate_Script.ps1
```
```
.\Certificaten.ps1
```
## Certificaten
### Certificaten nakijken
```
Get-ChildItem -Path Cert:\LocalMachine\My
```
```
Get-ChildItem -Path Cert:\CurrentUser\My
```
```
Get-ChildItem -Path Cert:\LocalMachine\CA
```
```
Get-ChildItem -Path Cert:\CurrentUser\CA
```
## OU's
### OU's nakijken
```
Get-ADOrganizationalUnit -Filter * -SearchBase "OU=Users,OU=Agilenet,DC=ad,DC=go1-agilenet,DC=internal" | Select-Object Name, DistinguishedName
```
## Users
### Users nakijken
```
Get-ADUser -Filter * -SearchBase "OU=Users,OU=Agilenet,DC=ad,DC=go1-agilenet,DC=internal" | Select-Object Name, SamAccountName, DistinguishedName
```
## DNS
### DNS server instellen
### DNS server nakijken
```
Get-DnsServerResourceRecord -ZoneName "ad.go1-agilenet.internal"
```
```
Get-DnsServerResourceRecord -ZoneName "101.168.192.in-addr.arpa"
```
## DHCP
### DHCP server nakijken
```
Eventuele controle van authorisatie:
Get-DhcpServerInDc
```
```
Ophalen Scope:
Get-DhcpServerv4OptionValue -ScopeId 192.168.101.0
```
```
Get-Service Dhcp
```
## Shared folder
### Shared folder controleren
```

```
## Group Policy
### Group Policy nakijken
Voor het nakijken van de group policy zul je moeten inloggen via de Windows Client. Je logt 1 keer in met een 'Employee' account en 1 keer met een 'Employer' account. Je zou volgende output moeten krijgen:
- 'Employee' account: Deze zien de hoofdmap UserShares, maar kunnen niet kijken in de onderliggende mappen die niet van zichzelf zijn
- 'Employer' account: Idem Employee
- 'Admin'    account: Deze ziet de hoofdmap UserShares, en alle onderliggende mappen van alle 'Employees' en 'Employers' 