#!/bin/bash

set -e

# Update system
apt update -y
apt install -y docker.io docker-compose

systemctl enable docker
systemctl start docker

# Create Strapi folder
mkdir -p /strapi

# Create docker-compose.yml
cat <<EOF > /strapi/docker-compose.yml
version: '3'
services:
  strapi:
    image: strapi/strapi
    container_name: strapi
    ports:
      - "1337:1337"
    volumes:
      - ./app:/srv/app
    environment:
      - NODE_ENV=production
EOF

# Start Strapi
cd /strapi
docker-compose up -d

