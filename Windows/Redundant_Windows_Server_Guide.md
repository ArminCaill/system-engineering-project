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
VBoxManage createvm --name "WindowsServer2022_Redundant" --ostype "Windows2016_64" --register
VBoxManage modifyvm "WindowsServer2022_Redundant" --memory 2048 --nic1 nat
VBoxManage createhd --filename "C:\Users\louis\VirtualBox VMs\WindowsServer2022_Redundant\WindowsServer2022_Redundant.vdi" --size 20480
VBoxManage storagectl "WindowsServer2022_Redundant" --name "SATA Controller" --add sata --controller IntelAhci
VBoxManage storageattach "WindowsServer2022_Redundant" --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium "C:\Users\louis\VirtualBox VMs\WindowsServer2022_Redundant\WindowsServer2022_Redundant.vdi"
VBoxManage modifyvm "WindowsServer2022_Redundant" --boot1 dvd --boot2 disk --boot3 none --boot4 none
VBoxManage storageattach "WindowsServer2022_Redundant" --storagectl "SATA Controller" --port 1 --device 0 --type dvddrive --medium "C:\Users\louis\Downloads\en-us_windows_server_2022_x64_dvd_620d7eac.iso"
```
###
Product Key om windows server 2022 te activeren:
```
TBQY8-VNJ6B-VHP2Q-CTH4M-WHX7J
```
### Mapje scripts kopiëren naar Windows Server
 ```
VBoxManage guestcontrol "WindowsServer2022_Redundant" copyto "C:\Users\louis\VirtualBox VMs\Scripts" "C:\Documents" --username Administrator --password Root123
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
### DC toevoegen aan bestaand domein
```
Install-ADDSDomainController -DomainName "ad.go1-agilenet.internal" -Credential (Get-Credential) -InstallDns:$true -Force:$true
```