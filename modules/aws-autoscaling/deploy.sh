#!/bin/bash
# Web-tier user data: install nginx and serve a demo site.
# The database is Aurora (RDS) — nothing database-related is installed
# here. No full OS upgrade: it slows every instance launch and can fail
# on package locks.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get -y install nginx unzip
cd /var/www/html
wget --tries=3 https://www.tooplate.com/zip-templates/2135_mini_finance.zip
unzip -o 2135_mini_finance.zip
rm -rf 2135_mini_finance.zip index.nginx-debian.html
cd 2135_mini_finance/
mv * ../
# Return to /var/www/html before removing the (now empty) template
# directory: the old script ran `rm -rf 2135_mini_finance/` from inside
# that directory, where the path does not exist, so the empty directory
# was left behind on every instance launch.
cd ..
rm -rf 2135_mini_finance/
# Fail the boot script loudly on a broken nginx config instead of
# restarting into a dead web server that only the ALB health check sees.
nginx -t
systemctl enable nginx
systemctl restart nginx
