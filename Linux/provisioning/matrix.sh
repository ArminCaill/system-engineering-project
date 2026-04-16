#!/bin/bash
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't hide errors within pipes

# OPENSSL variabelen
CERT_DIR=/srv/synapse
DOMAIN="*.go1-agilenet.internal"
CERT_NAME=go1-agilenet.internal.crt
KEY_NAME=go1-agilenet.internal.key

# Toetsenbord omzetten naar AZERTY
loadkeys be >/dev/null

# Variabele SELinux log
AUDIT_LOG="/var/log/audit/audit.log"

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

#----------------------------------------------------------------------------------------------------
# Firewall
#----------------------------------------------------------------------------------------------------
dnf install firewalld -y >/dev/null

# Firewall automatisch laten opstarten
systemctl enable --now firewalld >/dev/null 2>&1

# Matrix poorten openen
firewall-cmd --add-port=8448/tcp --permanent
firewall-cmd --add-port=443/tcp --permanent
firewall-cmd --reload >/dev/null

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
# Matrix
#----------------------------------------------------------------------------------------------------
dnf install -y libtiff-devel libjpeg-devel freetype-devel libwebp-devel tk-devel redhat-rpm-config libffi-devel openssl-devel python3-devel -y >/dev/null
echo "Libraries geïnstalleerd"
dnf groupinstall -y "Development Tools" >/dev/null
echo "Development Tools geïnstalleerd"

pip install --upgrade pip >/dev/null 2>&1
pip install --upgrade setuptools >/dev/null 2>&1
echo "Pip en setuptools geüpdatet"

pip install matrix-synapse >/dev/null 2>&1
echo "Matrix, pip en setuptools geïnstalleerd"

mkdir /srv/synapse >/dev/null
echo "Map aangemaakt"

#-------------------------------------------------------------------------------------------
# Certificaten
#-------------------------------------------------------------------------------------------
# Certificaten aanmaken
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
#----------------------------------------------------------------------------------------------------

cd /srv/synapse >/dev/null
cat <<EOF > homeserver.yaml
# Configuration file for Synapse.
#
# This is a YAML file: see [1] for a quick introduction. Note in particular
# that *indentation is important*: all the elements of a list or dictionary
# should have the same indentation.
#
# [1] https://docs.ansible.com/ansible/latest/reference_appendices/YAMLSyntax.html
#
# For more information on how to configure Synapse, including a complete accounting of
# each option, go to docs/usage/configuration/config_documentation.md or
# https://element-hq.github.io/synapse/latest/usage/configuration/config_documentation.html
server_name: "go1-agilenet.internal"
pid_file: /srv/synapse/homeserver.pid
listeners:
  - port: 8008
    tls: false
    type: http
    x_forwarded: true
    bind_addresses: ['::1', '127.0.0.1']
    resources:
      - names: [client, federation]
        compress: false
database:
  name: sqlite3
  args:
    database: /srv/synapse/homeserver.db
log_config: "/srv/synapse/go1-agilenet.internal.log.config"
media_store_path: /srv/synapse/media_store
registration_shared_secret: "F-KoV5I&7fB@Dqw9Fr.*7zlA+D&V#rhfFACV21IL0FdPRwDR-8"
report_stats: false
macaroon_secret_key: "UqXLjXC~kq2pH:vlaUD2=v6yR_,UQz,0:igX,3@L&t-4kUf2+Y"
form_secret: "~s+EQjtB7;VmmmIJ1s;@.9-QFI7TL+A--Go@1r#Dcr+QHlag47"
signing_key_path: "/srv/synapse/go1-agilenet.internal.signing.key"
trusted_key_servers:
  - server_name: "matrix.org"
tls_certificate_path: "/srv/synapse/go1-agilenet.internal.crt"
tls_private_key_path: "/srv/synapse/go1-agilenet.internal.key"


# vim:ft=yaml
EOF
echo "Configuratiebestand aangemaakt"

/usr/local/bin/synctl start >/dev/null 2>&1
echo "Matrix gestart"

/usr/local/bin/register_new_matrix_user -c homeserver.yaml http://localhost:8008 -u charan -p charan -a >/dev/null
/usr/local/bin/register_new_matrix_user -c homeserver.yaml http://localhost:8008 -u renzo -p renzo -a >/dev/null
/usr/local/bin/register_new_matrix_user -c homeserver.yaml http://localhost:8008 -u gianni -p gianni -a >/dev/null
/usr/local/bin/register_new_matrix_user -c homeserver.yaml http://localhost:8008 -u armin -p armin -a >/dev/null
/usr/local/bin/register_new_matrix_user -c homeserver.yaml http://localhost:8008 -u louis -p louis -a >/dev/null
echo "Gebruikers aangemaakt"

#----------------------------------------------------------------------------------------------------
# SELinux
#----------------------------------------------------------------------------------------------------
# Genereer een policy module
audit2allow -a -M my_policy < $AUDIT_LOG >/dev/null
echo "SELinux policy gegenereerd"

# Compileer de module
semodule -i my_policy.pp >/dev/null
echo "SELinux policy geïnstalleerd"
#----------------------------------------------------------------------------------------------------

ip route delete default via 10.0.2.2
ip route add default via 192.168.101.206
echo "NAT route verwijderd"

echo "Script succesvol afgerond"