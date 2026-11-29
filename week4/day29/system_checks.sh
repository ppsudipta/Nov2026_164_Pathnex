#!/bin/bash

echo "=== CPU ==="
top -bn1 | head -n 5

echo "=== Memory ==="
free -h

echo "=== Disk ==="
df -h /

echo "=== IP ==="
hostname -I

echo "=== Top process ==="
ps aux --sort=-%cpu | head -n 2
