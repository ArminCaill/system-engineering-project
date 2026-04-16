#!/bin/bash
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't hide errors within pipes

# OPENSSL variabelen
CERT_DIR=/etc/nginx/ssl
DOMAIN="*.go1-agilenet.internal"
CERT_NAME=go1-agilenet.internal.crt
KEY_NAME=go1-agilenet.internal.key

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
dnf install -y epel-release >/dev/null

#----------------------------------------------------------------------------------------------------
# Firewall
#----------------------------------------------------------------------------------------------------
dnf install firewalld -y >/dev/null

# Firewall automatisch laten opstarten
systemctl enable --now firewalld >/dev/null 2>&1

# Proxy poorten doorlaten
firewall-cmd --permanent --zone=public --add-port=8000/tcp >/dev/null
firewall-cmd --permanent --zone=public --add-port=8001/tcp >/dev/null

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
# Nginx
#----------------------------------------------------------------------------------------------------
# Nginx installeren
dnf install nginx -y >/dev/null 2>&1

# Nginx starten en automatisch laten starten
systemctl enable --now nginx >/dev/null 2>&1

echo "Nginx geïnstalleerd"

#---------------------------------------------------------------------------------------------------
# Certificaten
#---------------------------------------------------------------------------------------------------
mkdir -p $CERT_DIR

chown -R nginx:nginx /etc/nginx/ssl

dnf install openssl -y >/dev/null
echo "OpenSSL geïnstalleerd"

# Generate private key
openssl genrsa -out $CERT_DIR/$KEY_NAME 2048
echo "Private key gegenereerd"

# Generate certificate signing request (CSR)
openssl req -new -key $CERT_DIR/$KEY_NAME -out $CERT_DIR/$DOMAIN.csr -subj "/CN=$DOMAIN"
echo "CSR gegenereerd"

# Generate self-signed certificate
openssl x509 -req -days 365 -in $CERT_DIR/$DOMAIN.csr -signkey $CERT_DIR/$KEY_NAME -out $CERT_DIR/$CERT_NAME >/dev/null 2>&1
echo "Self-signed certificaat gegenereerd"
#-------------------------------------------------------------------------------------------

# Nginx configuratie aanpassen
cat <<'EOF' > /etc/nginx/conf.d/g01.conf
server {
    listen 8000 ssl http2;
    server_name 192.168.101.225;
    proxy_hide_header Server;

    ssl_certificate /etc/nginx/ssl/go1-agilenet.internal.crt;
    ssl_certificate_key /etc/nginx/ssl/go1-agilenet.internal.key;

    location / {
        proxy_pass http://192.168.101.194;
    }
}

server {
    listen 8001 ssl http2;
    server_name 192.168.101.225;
    proxy_hide_header Server;

    ssl_certificate /etc/nginx/ssl/go1-agilenet.internal.crt;
    ssl_certificate_key /etc/nginx/ssl/go1-agilenet.internal.key;

    location / {
        proxy_pass http://192.168.101.196;
    }
}
EOF

#----------------------------------------------------------------------------------------------------
# Reverse Proxy Hardening
#----------------------------------------------------------------------------------------------------
#Gebruik sed om tekst toe te voegen aan het NGINX-configuratiebestand
sed -i '/http {/a \    server_tokens off;' /etc/nginx/nginx.conf >/dev/null
#----------------------------------------------------------------------------------------------------

# Syntax controleren
if  nginx -t >/dev/null 2>&1; then
    echo "Nginx geïnstalleerd en geconfigureerd"
else
    echo "Nging geïnstalleerd, fout met configuratie"
fi

#----------------------------------------------------------------------------------------------------
# SELinux
#----------------------------------------------------------------------------------------------------
setsebool -P httpd_can_network_relay 1 >/dev/null
setsebool -P httpd_can_network_connect 1 >/dev/null
echo "SELinux NGINX toegelaten"

semanage port -a -t http_port_t -p tcp 8000 >/dev/null
semanage port -a -t http_port_t -p tcp 8001 >/dev/null
echo "SELinux NGINX poorten toegelaten"

semanage fcontext -a -t httpd_sys_content_t /www/t.txt >/dev/null
echo "SELinux NGINX content toegelaten"

# Nginx herstarten
nginx -s reload >/dev/null
#----------------------------------------------------------------------------------------------------

# NAT Route verwijderen
ip route delete default via 10.0.2.2
ip route add default via 192.168.101.230
echo "NAT route verwijderd"

echo "Script succesvol afgerond"