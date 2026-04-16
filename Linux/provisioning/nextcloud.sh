#!/bin/bash
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't hide errors within pipes

# Nextcloud variabelen
IP_NEXT=192.168.101.196
IP_PROX=192.168.101.198 #192.168.101.225
ERROR_LOG_NEXTCLOUD=/var/log/httpd/nextcloud_error.log
ACCESS_LOG_NEXTCLOUD=/var/log/httpd/nextcloud_access.log

# Toetsenbord omzetten naar AZERTY
loadkeys be >/dev/null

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

# Starten op boot
systemctl enable --now httpd >/dev/null 2>&1

echo "Apache geïnstalleerd"
#----------------------------------------------------------------------------------------------------
# PHP
#----------------------------------------------------------------------------------------------------
dnf install https://rpms.remirepo.net/enterprise/remi-release-9.rpm -y >/dev/null 2>&1

dnf module reset php -y >/dev/null

dnf module install php:remi-8.2 -y >/dev/null 2>&1

dnf install -y php php-cli php-gd php-mbstring php-intl php-pecl-apcu php-mysqlnd php-opcache php-json php-zip php-redis php-imagick >/dev/null 2>&1

# PHP Controleren
if php -v >/dev/null; then
    echo "PHP geïnstalleerd en gevalideerd"
else
    echo "PHP geïnstalleerd maar NIET gevalideerd"
fi

#----------------------------------------------------------------------------------------------------
# Redis
#----------------------------------------------------------------------------------------------------
dnf install redis -y >/dev/null 2>&1

# Redis starten en automatisch laten starten
systemctl enable --now redis >/dev/null 2>&1

echo "Redis geïnstalleerd"

#----------------------------------------------------------------------------------------------------
# Nextcloud
#----------------------------------------------------------------------------------------------------
# Nextcloud downloaden
wget https://download.nextcloud.com/server/releases/nextcloud-29.0.0.zip >/dev/null 2>&1

# Nextcloud uitpakken
unzip nextcloud-29.0.0.zip >/dev/null 2>&1

# Nextcloud map kopiëren naar /var/www/html
cp -R nextcloud/ /var/www/html/ >/dev/null
 
# Nextcloud databestand aanmaken
mkdir /var/www/html/nextcloud/data >/dev/null

# Nextcloud apache bestand
cat <<EOF > /etc/httpd/conf.d/nextcloud.conf
<VirtualHost *:80>
  DocumentRoot /var/www/html/nextcloud/
  ServerName  $IP_NEXT

  <Directory /var/www/html/nextcloud/>
    Require all granted
    AllowOverride All
    Options FollowSymLinks MultiViews

    <IfModule mod_dav.c>
      Dav off
    </IfModule>

  </Directory>
    ErrorLog $ERROR_LOG_NEXTCLOUD
    CustomLog $ACCESS_LOG_NEXTCLOUD combined

</VirtualHost>
EOF

# Apache rechten geven tot de nextcloud map
chown -R apache:apache /var/www/html/nextcloud >/dev/null

# HTTP/2 Aanvaarden
echo 'Protocols h2 h2c http/1.1
<IfModule mod_setenvif.c>
SetEnvIf X-Forwarded-Proto "^https$" HTTPS
</IfModule>' >> /etc/httpd/conf/httpd.conf

# ServerTokens en ServerName toevoegen aan config.
sed -i 's/^#*ServerTokens .*/ServerTokens Prod/' /etc/httpd/conf/httpd.conf
sed -i 's/^#*ServerName .*/ServerName ad.g01-agilenet.internal/' /etc/httpd/conf/httpd.conf

echo "Nextcloud geïnstalleerd"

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
semanage fcontext -a -t httpd_sys_rw_content_t '/var/www/html/nextcloud/data(/.*)?' >/dev/null
semanage fcontext -a -t httpd_sys_rw_content_t '/var/www/html/nextcloud/config(/.*)?' >/dev/null
semanage fcontext -a -t httpd_sys_rw_content_t '/var/www/html/nextcloud/apps(/.*)?' >/dev/null
semanage fcontext -a -t httpd_sys_rw_content_t '/var/www/html/nextcloud/.htaccess' >/dev/null
semanage fcontext -a -t httpd_sys_rw_content_t '/var/www/html/nextcloud/.user.ini' >/dev/null
semanage fcontext -a -t httpd_sys_rw_content_t '/var/www/html/nextcloud/3rdparty/aws/aws-sdk-php/src/data/logs(/.*)?' >/dev/null

setsebool -P httpd_can_network_connect_db on >/dev/null
setsebool -P httpd_can_network_connect on >/dev/null
setsebool -P httpd_can_sendmail on >/dev/null

restorecon -Rv '/var/www/html/nextcloud/' >/dev/null
echo "SELinux policy geïnstalleerd"
#----------------------------------------------------------------------------------------------------

ip route delete default via 10.0.2.2
ip route add default via 192.168.101.206
echo "NAT route verwijderd"

echo "Script succesvol afgerond"