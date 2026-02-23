#!/bin/bash

# Wait for database
sleep 10

# Run migrations
php artisan migrate --force

# Start PHP-FPM
php-fpm -D

# Start Nginx
nginx -g 'daemon off;'
