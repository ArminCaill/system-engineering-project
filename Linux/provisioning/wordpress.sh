#!/bin/bash
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't hide errors within pipes

# Wordpress variabelen
IP_WORD=192.168.101.194
IP_PROX=192.168.101.198 #192.168.101.225
ERROR_LOG_WORDPRESS=/var/log/httpd/wordpress_error.log
ACCESS_LOG_WORDPRESS=/var/log/httpd/wordpress_access.log
APACHE_CONF="/etc/httpd/conf/httpd.conf"

# SELinux aanzetten
if [ "$(getenforce)" != 'Enforcing' ]; then
   # Enable SELinux now
    setenforce 1
    echo "SELinux is now enforcing."

   # Change the config file
    sed -i 's/SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
    else
    echo "SELinux is already enforcing."
fi

# Toetsenbord omzetten naar AZERTY
loadkeys be >/dev/null

# nano installeren
dnf install nano -y >/dev/null

# EPEL Repo toevoegen
dnf install -y epel-release yum-utils unzip curl wget bash-completion policycoreutils-python-utils mlocate bzip2 >/dev/null

#----------------------------------------------------------------------------------------------------
# Firewall
#----------------------------------------------------------------------------------------------------
dnf install firewalld -y >/dev/null

# Firewall automatisch laten opstarten
systemctl enable --now firewalld >/dev/null 2>&1

# Enkel proxy toelaten
firewall-cmd --permanent --add-rich-rule='rule family="ipv4" source address='$IP_PROX' port port="80" protocol="tcp" accept' >/dev/null

# Firewall reloaden
systemctl reload firewalld >/dev/null

echo "Firewall geïnstalleerd"

#----------------------------------------------------------------------------------------------------
# SSH
#----------------------------------------------------------------------------------------------------
if ! grep -q "^PermitRootLogin" /etc/ssh/sshd_config; then
    echo "PermitRootLogin no" |  tee -a /etc/ssh/sshd_config > /dev/null
fi

 systemctl restart sshd >/dev/null
echo "Root login disabled"

#----------------------------------------------------------------------------------------------------
# Apache
#----------------------------------------------------------------------------------------------------
dnf install httpd -y >/dev/null

# Starten (op boot)
systemctl enable --now httpd >/dev/null 2>&1

echo "Apache geïnstalleerd"
#----------------------------------------------------------------------------------------------------
# PHP met extensions Installeren
#----------------------------------------------------------------------------------------------------
# PHP en extra packages installeren
dnf install php php-curl php-bcmath php-gd php-soap php-mbstring php-mysqlnd php-xml php-intl php php-cli php-gd php-mbstring php-intl php-pecl-apcu php-mysqlnd php-opcache php-json php-zip -y >/dev/null

# PHP Controleren
if php -v >/dev/null; then
    echo "PHP geïnstalleerd en gevalideerd"
else
    echo "PHP geïnstalleerd maar niet gevalideerd"
fi

#----------------------------------------------------------------------------------------------------
# Wordpress
#----------------------------------------------------------------------------------------------------
# Package downloaden
wget https://wordpress.org/latest.tar.gz >/dev/null 2>&1

# Bestand uitpakken
tar -xvzf latest.tar.gz >/dev/null

# Verplaats bestanden naar webroot directory
cp -R wordpress/ /var/www/html/ >/dev/null

echo "Wordpress geïnstalleerd"

# Apache rechten geven tot de wordpress map
chown -R apache:apache /var/www/html/wordpress >/dev/null

# Apache bestand aanmaken en invullen
cat <<EOF > /etc/httpd/conf.d/wordpress.conf
<VirtualHost *:80>
    ServerName $IP_WORD
    DocumentRoot /var/www/html/wordpress

    <Directory /var/www/html/wordpress>
        Options FollowSymlinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog $ERROR_LOG_WORDPRESS
    CustomLog $ACCESS_LOG_WORDPRESS combined
</VirtualHost>
EOF

# HTTP/2 Aanvaarden
echo 'Protocols h2 h2c http/1.1
<IfModule mod_setenvif.c>
SetEnvIf X-Forwarded-Proto "^https$" HTTPS
</IfModule>' >> /etc/httpd/conf/httpd.conf

# Controleer of de ServerTokens directive al bestaat
if grep -q "ServerTokens" "$APACHE_CONF"; then
    # Verberg versie-informatie door ServerTokens in te stellen op "Prod"
     sed -i 's/^ServerTokens.*/ServerTokens Prod/' "$APACHE_CONF"
else
    # Voeg ServerTokens directive toe en stel in op "Prod"
    echo "ServerTokens Prod" |  tee -a "$APACHE_CONF" >/dev/null
fi
echo "Versie-informatie van Apache-webserver verborgen."

#----------------------------------------------------------------------------------------------------
# Apache controleren, herstarten
#----------------------------------------------------------------------------------------------------
# Apache syntax controleren
if  apachectl configtest >/dev/null 2>&1; then
    echo "Apache syntax OK"
    systemctl restart httpd >/dev/null
else
    echo "Apache syntak NIET OK"
fi

#----------------------------------------------------------------------------------------------------
# SELinux
#----------------------------------------------------------------------------------------------------
setsebool -P httpd_can_network_connect 1 >/dev/null
semanage fcontext -a -t httpd_sys_rw_content_t "/var/www/html/wordpress(/.*)?" >/dev/null
restorecon -Rv /var/www/html/wordpress >/dev/null
echo "SELinux wordpress toegelaten"
#----------------------------------------------------------------------------------------------------

ip route delete default via 10.0.2.2
ip route add default via 192.168.101.206
echo "NAT route verwijderd"

echo "Script succesvol afgerond"