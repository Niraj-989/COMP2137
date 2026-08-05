#!/bin/bash

VERBOSE=""

if [ "$1" == "-verbose" ]
then
    VERBOSE="-verbose"
fi


echo "Copying configure-host.sh to server1..."

scp configure-host.sh remoteadmin@server1-mgmt:/root

if [ $? -ne 0 ]
then
    echo "Error copying script to server1"
    exit 1
fi


echo "Configuring server1..."

ssh remoteadmin@server1-mgmt -- /root/configure-host.sh $VERBOSE \
-name loghost \
-ip 192.168.16.241 \
-hostentry webhost 192.168.16.242


if [ $? -ne 0 ]
then
    echo "Error configuring server1"
    exit 1
fi



echo "Copying configure-host.sh to server2..."

scp configure-host.sh remoteadmin@server2-mgmt:/root

if [ $? -ne 0 ]
then
    echo "Error copying script to server2"
    exit 1
fi


echo "Configuring server2..."

ssh remoteadmin@server2-mgmt -- /root/configure-host.sh $VERBOSE \
-name webhost \
-ip 192.168.16.242 \
-hostentry loghost 192.168.16.241


if [ $? -ne 0 ]
then
    echo "Error configuring server2"
    exit 1
fi



echo "Updating local host entries..."

sudo ./configure-host.sh $VERBOSE \
-hostentry loghost 192.168.16.241

sudo ./configure-host.sh $VERBOSE \
-hostentry webhost 192.168.16.242


echo "Lab 3 completed successfully"

