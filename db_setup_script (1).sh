#!/bin/bash

# Written by XxTheSunxX

# test script for setting up db servers

echo "Updating Rocky"
dnf -y update

echo "Installing nvme-cli"
echo " "
dnf install -y nvme-cli

echo "Installing vim"
echo " "
dnf install -y vim

echo "Installing parted"
echo " "
dnf install -y parted

echo "Checking drives:"
echo " "
nvme id-ns -H /dev/nvme0n1 | grep ^LBA
nvme id-ns -H /dev/nvme1n1 | grep ^LBA
nvme id-ns -H /dev/nvme2n1 | grep ^LBA
nvme id-ns -H /dev/nvme3n1 | grep ^LBA

# if needs to be formatted, type 'y'
read -t 5 -p "Run nvme formater: y or n " inputA
if [[ "$inputA" != "n" ]]; then

	echo "Formating"
	echo " "

	echo "Formating drive: /dev/nvme0n1"
	echo " "
	nvme format -lbaf=1 /dev/nvme0n1
	echo "Formating drive: /dev/nvme1n1"
	echo " "
	nvme format -lbaf=1 /dev/nvme1n1
	echo "Formating drive: /dev/nvme2n1"
	echo " "
	nvme format -lbaf=1 /dev/nvme2n1
	echo "Formating drive: /dev/nvme3n1"
	echo " "
	nvme format -lbaf=1 /dev/nvme3n1
else
	echo "Exiting"
fi

echo " "

# testing GPT set up
echo "Setting up GPT partiion type for all disks"
parted /dev/nvme0n1 --script mklabel gpt
parted /dev/nvme1n1 --script mklabel gpt
parted /dev/nvme2n1 --script mklabel gpt
parted /dev/nvme3n1 --script mklabel gpt

# setting partition to 7TB each
echo "Setting each disk to 7TB"
parted /dev/nvme0n1 --script mkpart primary 0% 7750GB
parted /dev/nvme1n1 --script mkpart primary 0% 7750GB
parted /dev/nvme2n1 --script mkpart primary 0% 7750GB
parted /dev/nvme3n1 --script mkpart primary 0% 7750GB

# setting the disk type to "Linux RAID"
echo "Setting disk type to Linux RAID"
parted /dev/nvme0n1 --script set 1 raid on
parted /dev/nvme1n1 --script set 1 raid on
parted /dev/nvme2n1 --script set 1 raid on
parted /dev/nvme3n1 --script set 1 raid on
echo " "

# creating RAID array
echo "Creating mdadm RAID 0 array"
mdadm --create /dev/md0 --level=0 --raid-devices=4 /dev/nvme0n1p1 /dev/nvme1n1p1 /dev/nvme2n1p1 /dev/nvme3n1p1

# create LVM for RAID
echo "Create LVM for the RAID"
pvcreate /dev/md0
vgcreate raid-28T /dev/md0
lvcreate -n raid-28T -l 100%FREE raid-28T

# create filesystem
echo "create filesystem"
mkfs.xfs /dev/raid-28T/raid-28T

# create mounting file
mkdir /media/raid-28T
