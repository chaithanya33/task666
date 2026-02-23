# React + Laravel Docker Application

Complete sample application with React frontend, Laravel backend, and MySQL database.

## Project Structure

```
.
├── frontend/              # React application
│   ├── src/
│   ├── public/
│   ├── Dockerfile
│   └── nginx.conf
├── backend/               # Laravel API
│   ├── app/
│   ├── routes/
│   ├── Dockerfile
│   └── nginx-laravel.conf
├── docker-compose.yml
└── deploy-ec2.sh
```

## Local Development Setup

### Prerequisites
- Docker
- Docker Compose

### Steps

1. **Clone or create the project structure**

2. **Setup Laravel Backend**
```bash
cd backend
chmod +x ../setup-laravel.sh
../setup-laravel.sh
```

3. **Install Laravel dependencies** (if not using Docker yet)
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

4. **Start Docker containers**
```bash
docker-compose up -d
```

5. **Run Laravel migrations**
```bash
docker-compose exec backend php artisan migrate
docker-compose exec backend php artisan db:seed  # Optional: seed sample data
```

6. **Access the application**
- Frontend: http://localhost:3000
- Backend API: http://localhost:8000/api/test

## EC2 Amazon Linux Deployment

### Step 1: Launch EC2 Instance

1. Launch Amazon Linux 2023 instance
2. Configure Security Group:
   - Port 22 (SSH)
   - Port 80 (HTTP)
   - Port 443 (HTTPS)
   - Port 3000 (React - optional for testing)
   - Port 8000 (Laravel - optional for testing)

### Step 2: Connect to EC2

```bash
ssh -i your-key.pem ec2-user@your-ec2-ip
```

### Step 3: Run Deployment Script

```bash
# Upload deploy-ec2.sh to EC2
chmod +x deploy-ec2.sh
./deploy-ec2.sh

# Log out and log back in
exit
ssh -i your-key.pem ec2-user@your-ec2-ip
```

### Step 4: Deploy Application

```bash
# Upload your project files or clone from git
git clone your-repo-url
cd your-project

# Setup Laravel
cd backend
chmod +x ../setup-laravel.sh
../setup-laravel.sh
cd ..

# Start containers
docker-compose up -d

# Setup Laravel inside container
docker-compose exec backend php artisan key:generate
docker-compose exec backend php artisan migrate --force
```

### Step 5: Configure Production Settings

1. **Update backend/.env**
```bash
APP_ENV=production
APP_DEBUG=false
APP_URL=http://your-ec2-ip
```

2. **Update docker-compose.yml ports** (optional - use nginx reverse proxy)
```yaml
frontend:
  ports:
    - "80:80"  # Change from 3000:80
```

## Production Recommendations

### 1. Use Nginx Reverse Proxy

Create `/etc/nginx/conf.d/app.conf`:
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /api {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### 2. Setup SSL with Let's Encrypt

```bash
sudo yum install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-domain.com
```

### 3. Environment Variables

Update `.env` files with production values:
- Strong database passwords
- Proper APP_KEY
- Correct APP_URL
- Disable debug mode

### 4. Database Backups

```bash
# Backup
docker-compose exec db mysqldump -u laravel_user -p laravel_app > backup.sql

# Restore
docker-compose exec -T db mysql -u laravel_user -p laravel_app < backup.sql
```

## Useful Commands

```bash
# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Stop services
docker-compose down

# Rebuild containers
docker-compose up -d --build

# Access Laravel container
docker-compose exec backend bash

# Run Laravel commands
docker-compose exec backend php artisan migrate
docker-compose exec backend php artisan cache:clear
```

## Troubleshooting

### Frontend can't connect to backend
- Check nginx.conf proxy settings
- Verify backend is running: `docker-compose ps`
- Check backend logs: `docker-compose logs backend`

### Database connection issues
- Wait 10-15 seconds after starting containers
- Check DB credentials in backend/.env
- Verify database container: `docker-compose exec db mysql -u laravel_user -p`

### Permission errors in Laravel
```bash
docker-compose exec backend chown -R www-data:www-data storage bootstrap/cache
docker-compose exec backend chmod -R 775 storage bootstrap/cache
```

## License

MIT
