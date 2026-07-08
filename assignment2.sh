#!/bin/bash

echo "======================================"
echo " COMP2137 Assignment 2 Configuration "
echo "======================================"

if [ "$EUID" -ne 0 ]; then
    echo "[ERROR] Run this script as root"
    exit 1
fi

# -------------------------------
# Network configuration
# -------------------------------

echo "[INFO] Updating network configuration"

NETPLAN="/etc/netplan/10-lxc.yaml"

cp $NETPLAN ${NETPLAN}.backup

sed -i 's/192.168.16.241\/24/192.168.16.21\/24/' $NETPLAN

netplan apply

echo "[OK] Network updated"


# -------------------------------
# Hosts file
# -------------------------------

echo "[INFO] Updating hosts file"

sed -i '/server1/d' /etc/hosts

echo "192.168.16.21 server1" >> /etc/hosts

echo "[OK] Hosts updated"


# -------------------------------
# Software installation
# -------------------------------

echo "[INFO] Installing Apache and Squid"

apt update -y
apt install -y apache2 squid


systemctl enable apache2
systemctl start apache2

systemctl enable squid
systemctl start squid

echo "[OK] Services running"


# -------------------------------
# User creation
# -------------------------------

USERS="
dennis
aubrey
captain
snibbles
brownie
scooter
sandy
perrier
cindy
tiger
yoda
"


echo "[INFO] Creating users"


for USER in $USERS
do

    if id "$USER" >/dev/null 2>&1
    then
        echo "[OK] $USER exists"
    else
        echo "[ACTION] Creating $USER"
        useradd -m -s /bin/bash $USER
    fi


    mkdir -p /home/$USER/.ssh

    chmod 700 /home/$USER/.ssh

    chown $USER:$USER /home/$USER/.ssh


    if [ ! -f /home/$USER/.ssh/id_rsa ]
    then
        su - "$USER" -c ssh-keygen -t rsa -N "" -f "/home/$USER/.ssh/id_rsa"


    fi


    if [ ! -f /home/$USER/.ssh/id_ed25519 ]
    then
        su - "$USER" -c ssh-keygen -t ed25519 -N "" -f /home/$USER/.ssh/id_ed25519"
    fi


    cat /home/$USER/.ssh/id_rsa.pub \
    /home/$USER/.ssh/id_ed25519.pub \
    > /home/$USER/.ssh/authorized_keys


    chmod 600 /home/$USER/.ssh/authorized_keys

    chown -R $USER:$USER /home/$USER/.ssh

done


# -------------------------------
# Dennis sudo access
# -------------------------------

echo "[INFO] Adding sudo access for dennis"

usermod -aG sudo dennis


echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG4rT3vTt99Ox5kndS4HmgTrKBT8SKzhK4rhGkEVGlCI student@generic-vm" \
>> /home/dennis/.ssh/authorized_keys


chown dennis:dennis /home/dennis/.ssh/authorized_keys


echo "======================================"
echo " Assignment 2 completed successfully "
echo "======================================"
