#!/bin/bash

echo "1) IP"
echo "2) Disk"
echo "3) Memory"

read -p "Choose option: " opt

case $opt in
  1) hostname -I ;;
  2) df -h ;;
  3) free -h ;;
  *) echo "Invalid choice" ;;
esac
