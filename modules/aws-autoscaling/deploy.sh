#!/bin/bash
# Web-tier user data: install nginx and serve a demo site.
# The database is Aurora (RDS) — nothing database-related is installed
# here. No full OS upgrade: it slows every instance launch and can fail
# on package locks.
set -e

apt-get update -y
apt-get -y install nginx
cd /var/www/html
wget https://www.tooplate.com/zip-templates/2135_mini_finance.zip
apt-get -y install unzip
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
systemctl enable nginx
systemctl restart nginx