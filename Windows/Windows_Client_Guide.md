# Windows Client Instellen
In deze gids wordt uitgelegd hoe je stap voor stap een Windows Client GUI via VboxManage en scripts kan opstellen voor het project SEP.
# Host PC
## VM aanmaken
### Navigeer naar de VboxManage map
```
cd C:\Program Files\Oracle\VirtualBox\
```
### VboxManage script uitvoeren
```
VBoxManage createvm --name "WindowsClient" --ostype "Windows10_64" --register
VBoxManage modifyvm "WindowsClient" --memory 4096 --nic1 nat
VBoxManage createhd --filename "C:\Users\louis\VirtualBox VMs\WindowsClient\WindowsClient.vdi" --size 20480
VBoxManage storagectl "WindowsClient" --name "SATA Controller" --add sata --controller IntelAhci
VBoxManage storageattach "WindowsClient" --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium "C:\Users\louis\VirtualBox VMs\WindowsClient\WindowsClient.vdi"
VBoxManage modifyvm "WindowsClient" --boot1 dvd --boot2 disk --boot3 none --boot4 none
VBoxManage storageattach "WindowsClient" --storagectl "SATA Controller" --port 1 --device 0 --type dvddrive --medium "C:\Users\louis\Downloads\SW_DVD9_Win_Pro_10_20H2.10_64BIT_English_Pro_Ent_EDU_N_MLF_X22-76585.ISO"
```
### Product key om windows 10 te activeren
```
KVNRX-8BM7P-9M6HM-PD6DQ-9772C
```
### Mapje scripts kopiëren naar windows 10
```
VBoxManage guestcontrol "WindowsClient" copyto "C:\Users\priel\VirtualBox VMs\Scripts" "C:\Documents" --username WadeA --password Root123
```
# Windows Client
Doorloop de installatie van de windows client zoals gewoonlijk.
## Windows update uitzetten
```
Windows Toets + R
```
```
services.msc
```
```
Scrollen naar "Windows Update"
```
```
Properties --> Disabled --> Apply --> "Stop" 
```
## VboxGuestadditions
### VBoxGuestadditions CD toevoegen
Insert de guest additions via de gewoonlijke manier: Insert > insert VBoxGuestAdditions CD
### VboxGuestAdditions installeren
Naar de verkenner gaan en deze dan installeren of via Powershell (wat je zelf makkelijker vindt)
## IP-adres (DHCP)
```
ipconfig /all --> kijken naar naam adapter
```
Ophalen interface:
```
$nic = Get-NetAdapter -Name "naam_adapter"
```
Verwijder oude gateway:
```
$nic | Remove-NetRoute -Confirm:$false
```
DHCP activeren:
```
$nic | Set-NetIpInterface -DHCP Enabled
```
DNS-servers instellen via DHCP (niet nodig):
```
$nic | Set-DnsClientServerAddress -ResetServerAddresses
```
```
ipconfig (/all)
ipconfig /release
ipconfig /renew
ipconfig (/all)
```
## IP-adres via DHCP niet mogelijk
Statisch IP-adres ingeven binnen range (ncpa.cpl):
IP-adres: 192.168.101.10
Subnetmask: 255.255.255.128
Default Gateway: 192.168.101.126
DNS-server: 192.168.101.195
## Installatie nodige tools (RSAT)
1. Eerst in instellingen de taal veranderen naar Nederlands (azerty)
2. In de zoekbalk "Apps en features" ingeven
3. "Optional features" indrukken
4. Dan de nodige RSAT-tools installeren (AD, DHCP, DNS, Group Policy's, Server Manager)
## Client toevoegen aan de AD
1. Navigeren naar instellingen > System > About
2. Klik op "Rename this PC (advanced)" > "Change"
3. Bij "Member of" vul je bij domain de domeinnaam in:
ad.go1-agilenet.internal
4. Hierbij moet ook het IP-adres van de DNS-server ingegeven worden
5. Virtuele machine moet nu opnieuw opstarten
6. Je kan nu bestaande gebruikers toevoegen op het inlogscherm:
Aministrator: AD\Administrator
Employer: AD\Renzo_P
Employee: AD\Wade_A
## DNS testen
Opvragen configuratie DNS:
```
Get-DnsClient -InterfaceAlias "naam_adapter"
```
## Group Policy's testen
- Windows-toets + R > gpedit.msc
- Server Manager > Tools > Group Policy Management
# Bewijzen dat gebruiker geen rechten heeft op shared folder
1. Open verkenner
2. Navigeer naar de locatie van de shared folder
3. Probeer toegang te krijgen door te dubbelklikken, als de gebruiker geen toegangsrechten heeft dan zou hij een foutmelding moeten ontvangen

- Alternatief:
    Open een cmd en typ "net use", dit geeft een lijst met alle actieve netwerkverbindingen inclusief de shared folders. Als de gebruiker geen toegangsrechten heeft tot de shared folder, zou deze niet moeten weergegeven worden in de lijst

