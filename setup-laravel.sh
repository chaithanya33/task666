#!/bin/bash

# Laravel Backend Setup Script
# Run this in the backend directory

echo "Setting up Laravel backend..."

# Create necessary directories
mkdir -p storage/framework/{sessions,views,cache}
mkdir -p storage/logs
mkdir -p bootstrap/cache

# Copy .env file
if [ ! -f .env ]; then
    cp .env.example .env
    echo ".env file created"
fi

# Set permissions
chmod -R 775 storage bootstrap/cache

echo "Laravel setup complete!"
echo "Don't forget to:"
echo "1. Run 'composer install' inside the backend container"
echo "2. Run 'php artisan key:generate' inside the backend container"
echo "3. Run 'php artisan migrate' inside the backend container"
