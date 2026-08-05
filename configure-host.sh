#!/bin/bash

trap '' HUP INT TERM

VERBOSE=false

while [[ $# -gt 0 ]]
do
    case "$1" in
        -verbose)
            VERBOSE=true
            shift
            ;;
        -name)
            NEWNAME=$2
            shift 2
            ;;
        -ip)
            NEWIP=$2
            shift 2
            ;;
        -hostentry)
            ENTRYNAME=$2
            ENTRYIP=$3
            shift 3
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

msg()
{
    if $VERBOSE
    then
        echo "$1"
    fi
}


# Change hostname

if [ -n "$NEWNAME" ]
then
    CURRENT=$(hostname)

    if [ "$CURRENT" != "$NEWNAME" ]
    then
        hostnamectl set-hostname "$NEWNAME"

        sed -i "/127.0.1.1/c\127.0.1.1 $NEWNAME" /etc/hosts

        logger "Hostname changed to $NEWNAME"

        msg "Hostname changed to $NEWNAME"
    else
        msg "Hostname already correct"
    fi
fi


# Add host entry

if [ -n "$ENTRYNAME" ]
then
    if grep -q "$ENTRYNAME" /etc/hosts
    then
        sed -i "s/^.*$ENTRYNAME/$ENTRYIP $ENTRYNAME/" /etc/hosts

        logger "Updated host entry $ENTRYNAME"

        msg "Updated host entry $ENTRYNAME"
    else
        echo "$ENTRYIP $ENTRYNAME" >> /etc/hosts

        logger "Added host entry $ENTRYNAME"

        msg "Added host entry $ENTRYNAME"
    fi
fi
