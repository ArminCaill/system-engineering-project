#!/bin/bash
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't hide errors within pipes

# Toetsenbord omzetten naar AZERTY
loadkeys be >/dev/null

# nano installeren
dnf install nano -y >/dev/null

# SELinux aanzetten
if [ "$(getenforce)" != 'Enforcing' ]; then
    # Enable SELinux now
    setenforce 1 >/dev/null
    echo "SELinux is now enforcing."

    # Change the config file
    sed -i 's/SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
    else
    echo "SELinux is already enforcing."
fi

# Variale ip adres webserver
IP_WORD=192.168.101.194
IP_NEXT=192.168.101.196

#----------------------------------------------------------------------------------------------------
# Firewall
#----------------------------------------------------------------------------------------------------
dnf install firewalld -y >/dev/null

# Firewall automatisch laten opstarten
systemctl enable --now firewalld >/dev/null 2>&1

# Custom regels toevoegen zodat enkel wordpress, nextcloud en matrix binnenkan
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address='$IP_WORD' port port="3306" protocol="tcp" accept' >/dev/null
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address='$IP_NEXT' port port="3306" protocol="tcp" accept' >/dev/null
echo "Firewall doorgelaten"

# Firewall herstarten
systemctl reload firewalld >/dev/null

echo "Firewall geïnstalleerd"

#----------------------------------------------------------------------------------------------------
# SSH
#----------------------------------------------------------------------------------------------------
if ! grep -q "^PermitRootLogin" /etc/ssh/sshd_config; then
    echo "PermitRootLogin no" | tee -a /etc/ssh/sshd_config > /dev/null
fi

systemctl restart sshd >/dev/null
echo "Root login disabled"

#----------------------------------------------------------------------------------------------------
# MariaDB
#----------------------------------------------------------------------------------------------------
# MariaDB installeren
dnf install mariadb-server mariadb -y >/dev/null

# MariaDB starten en automatisch laten starten
systemctl enable --now mariadb >/dev/null 2>&1

# Wordpress databank aanmaken
mysql -u root<< EOF
CREATE DATABASE wordpress_db;
CREATE USER 'wordpress_user'@'$IP_WORD' IDENTIFIED BY 'DB_password';
GRANT ALL PRIVILEGES ON wordpress_db.* TO 'wordpress_user'@'$IP_WORD';
FLUSH PRIVILEGES;
exit
EOF

# Nextcloud databank aanmaken
mysql -u root<< EOF
CREATE DATABASE nextcloud_db;
CREATE USER 'nextcloud_user'@'$IP_NEXT' IDENTIFIED BY 'DB_password';
GRANT ALL PRIVILEGES ON nextcloud_db.* TO 'nextcloud_user'@'$IP_NEXT';
FLUSH PRIVILEGES;
exit
EOF

echo "Database geïnstalleerd en geconfigureerd"
#----------------------------------------------------------------------------------------------------

ip route delete default via 10.0.2.2
ip route add default via 192.168.101.206
echo "NAT route verwijderd"

echo "Script succesvol afgerond"