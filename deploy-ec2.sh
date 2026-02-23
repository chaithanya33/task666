#!/bin/bash

# EC2 Amazon Linux Deployment Script
# Run this script on your EC2 instance

echo "Starting deployment on EC2 Amazon Linux..."

# Update system
sudo yum update -y

# Install Docker
sudo yum install docker -y
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -a -G docker ec2-user

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Git
sudo yum install git -y

echo "Docker and Docker Compose installed successfully!"
echo "Please log out and log back in for group changes to take effect"
echo ""
echo "After logging back in, run:"
echo "1. Clone your repository or upload your files"
echo "2. cd to your project directory"
echo "3. Run: docker-compose up -d"
