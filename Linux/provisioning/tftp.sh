#!/bin/bash
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't hide errors within pipes

# Toetsenbord omzetten naar AZERTY
loadkeys be >/dev/null

# SELinux policy pad
AUDIT_LOG="/var/log/audit/audit.log"

#SELinux aanzetten
if [ "$(getenforce)" != 'Enforcing' ]; then
    # Enable SELinux now
    setenforce 1
    echo "SELinux is now enforcing."

    # Change the config file
    sed -i 's/SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
    else
    echo "SELinux is already enforcing."
fi

# nano installeren
dnf install nano -y >/dev/null

#----------------------------------------------------------------------------------------------------
# Firewall
#----------------------------------------------------------------------------------------------------
dnf install firewalld -y >/dev/null

# Firewall automatisch laten opstarten
systemctl enable --now firewalld >/dev/null 2>&1

echo "Firewall geïnstalleerd"

#----------------------------------------------------------------------------------------------------
# SSH
#----------------------------------------------------------------------------------------------------
if ! grep -q "^PermitRootLogin" /etc/ssh/sshd_config; then
    echo "PermitRootLogin no" | tee -a /etc/ssh/sshd_config > /dev/null
fi

systemctl restart sshd >/dev/null
echo "Root login disabled"

#-------------------------------------------------------------------------------------------->
# TFTP
#-------------------------------------------------------------------------------------------->
# Location of provisioning scripts and files
readonly PROVISIONING_SCRIPTS="/vagrant/provisioning/" >/dev/null
# Location of files to be copied to this server
readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/files/tftp/" >/dev/null

dnf install -y tftp-server tftp >/dev/null

cp /usr/lib/systemd/system/tftp.service /etc/systemd/system/tftp-server.service >/dev/null
cp /usr/lib/systemd/system/tftp.socket /etc/systemd/system/tftp-server.socket >/dev/null

cp "${PROVISIONING_FILES}"/tftp-server.service /etc/systemd/system/tftp-server.service >/dev/null

systemctl daemon-reload >/dev/null
systemctl enable tftp-server >/dev/null 2>&1
systemctl start tftp-server >/dev/null

echo "TFTP geïnstalleerd"

chmod 775 /var/lib/tftpboot >/dev/null

firewall-cmd --add-service=tftp --permanent >/dev/null
firewall-cmd --reload >/dev/null

echo "Firewall doorgelaten"

#----------------------------------------------------------------------------------------------------
# SELinux
#----------------------------------------------------------------------------------------------------
# Genereer een policy module
audit2allow -a -M my_policy < $AUDIT_LOG >/dev/null

# Compileer de module
semodule -i my_policy.pp >/dev/null
echo "SELinux policy gegenereerd en geïnstalleerd"
#----------------------------------------------------------------------------------------------------

ip route delete default via 10.0.2.2
ip route add default via 192.168.101.238
echo "NAT route verwijderd"

echo "Script succesvol afgerond"