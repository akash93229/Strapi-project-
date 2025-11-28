#!/bin/bash
set -e
# Simple user-data script for Amazon Linux 2 to install Docker and docker-compose and run Strapi
yum update -y
amazon-linux-extras install docker -y || true
service docker start || systemctl start docker
usermod -a -G docker ec2-user || true

# Install docker-compose
DOCKER_COMPOSE=/usr/local/bin/docker-compose
if [ ! -f "${DOCKER_COMPOSE}" ]; then
  curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o ${DOCKER_COMPOSE}
  chmod +x ${DOCKER_COMPOSE}
fi

# Create folder and docker-compose.yml for Strapi
STRAPI_DIR=/home/ec2-user/strapi
mkdir -p ${STRAPI_DIR}
chown ec2-user:ec2-user ${STRAPI_DIR}
cat > ${STRAPI_DIR}/docker-compose.yml <<'EOL'
version: '3'
services:
  strapi:
    image: strapi/strapi
    ports:
      - "1337:1337"
    volumes:
      - ./app:/srv/app
EOL

# Run as ec2-user
cd ${STRAPI_DIR}
/usr/local/bin/docker-compose up -d || /usr/bin/docker-compose up -d || true
