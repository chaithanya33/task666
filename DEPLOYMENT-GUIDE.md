# EC2 Deployment Step-by-Step Guide

## Prerequisites
- AWS Account
- EC2 Key Pair (.pem file)
- Domain name (optional but recommended)

## Step-by-Step Deployment

### 1. Launch EC2 Instance

1. Go to AWS Console → EC2 → Launch Instance
2. Choose: **Amazon Linux 2023 AMI**
3. Instance type: **t2.micro** (free tier) or **t2.small** (recommended)
4. Create or select key pair
5. Configure Security Group:
   ```
   Type            Protocol    Port    Source
   SSH             TCP         22      Your IP
   HTTP            TCP         80      0.0.0.0/0
   HTTPS           TCP         443     0.0.0.0/0
   Custom TCP      TCP         3000    0.0.0.0/0 (temporary)
   Custom TCP      TCP         8000    0.0.0.0/0 (temporary)
   ```
6. Launch instance

### 2. Connect to EC2

```bash
chmod 400 your-key.pem
ssh -i your-key.pem ec2-user@your-ec2-public-ip
```

### 3. Install Docker & Docker Compose

```bash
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

# Log out and back in
exit
```

### 4. Upload Project Files

**Option A: Using Git**
```bash
ssh -i your-key.pem ec2-user@your-ec2-ip
git clone your-repository-url
cd your-project-name
```

**Option B: Using SCP**
```bash
# From your local machine
scp -i your-key.pem -r ./project-folder ec2-user@your-ec2-ip:~/
```

### 5. Configure Laravel Backend

```bash
cd backend

# Create .env file
cp .env.example .env

# Edit .env file
nano .env
```

Update these values in `.env`:
```env
APP_ENV=production
APP_DEBUG=false
APP_URL=http://your-ec2-ip

DB_CONNECTION=mysql
DB_HOST=db
DB_PORT=3306
DB_DATABASE=laravel_app
DB_USERNAME=laravel_user
DB_PASSWORD=CHANGE_THIS_PASSWORD
```

```bash
# Create required directories
mkdir -p storage/framework/{sessions,views,cache}
mkdir -p storage/logs
mkdir -p bootstrap/cache

# Set permissions
chmod -R 775 storage bootstrap/cache

cd ..
```

### 6. Update Docker Compose for Production

Edit `docker-compose.yml`:
```yaml
version: '3.8'

services:
  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
    ports:
      - "80:80"  # Changed from 3000:80
    depends_on:
      - backend
    networks:
      - app-network
    restart: unless-stopped

  backend:
    build:
      context: ./backend
      dockerfile: Dockerfile
    ports:
      - "8000:8000"
    environment:
      - DB_HOST=db
      - DB_PORT=3306
      - DB_DATABASE=laravel_app
      - DB_USERNAME=laravel_user
      - DB_PASSWORD=CHANGE_THIS_PASSWORD
    depends_on:
      - db
    networks:
      - app-network
    restart: unless-stopped

  db:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: laravel_app
      MYSQL_USER: laravel_user
      MYSQL_PASSWORD: CHANGE_THIS_PASSWORD
      MYSQL_ROOT_PASSWORD: CHANGE_ROOT_PASSWORD
    volumes:
      - db-data:/var/lib/mysql
    networks:
      - app-network
    restart: unless-stopped

networks:
  app-network:
    driver: bridge

volumes:
  db-data:
```

### 7. Build and Start Containers

```bash
# Build containers
docker-compose build

# Start containers
docker-compose up -d

# Check status
docker-compose ps
```

### 8. Initialize Laravel

```bash
# Generate application key
docker-compose exec backend php artisan key:generate

# Run migrations
docker-compose exec backend php artisan migrate --force

# Create sample user (optional)
docker-compose exec backend php artisan tinker
# Then in tinker:
# User::create(['name' => 'Test User', 'email' => 'test@example.com', 'password' => bcrypt('password')]);
# exit
```

### 9. Verify Deployment

```bash
# Check logs
docker-compose logs -f

# Test backend API
curl http://localhost:8000/api/test

# Test from browser
# Visit: http://your-ec2-public-ip
```

### 10. Setup Domain (Optional)

1. **Point domain to EC2**
   - Add A record: `your-domain.com` → `your-ec2-ip`

2. **Install Nginx (as reverse proxy)**
```bash
sudo yum install nginx -y
sudo systemctl start nginx
sudo systemctl enable nginx
```

3. **Configure Nginx**
```bash
sudo nano /etc/nginx/conf.d/app.conf
```

Add:
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
```

```bash
sudo nginx -t
sudo systemctl restart nginx
```

4. **Setup SSL**
```bash
sudo yum install certbot python3-certbot-nginx -y
sudo certbot --nginx -d your-domain.com
```

### 11. Monitoring & Maintenance

```bash
# View logs
docker-compose logs -f backend
docker-compose logs -f frontend

# Restart services
docker-compose restart

# Update application
git pull
docker-compose down
docker-compose up -d --build

# Backup database
docker-compose exec db mysqldump -u laravel_user -pYOUR_PASSWORD laravel_app > backup-$(date +%Y%m%d).sql

# Restore database
docker-compose exec -T db mysql -u laravel_user -pYOUR_PASSWORD laravel_app < backup.sql
```

## Common Issues

### Issue: Can't access application
```bash
# Check if containers are running
docker-compose ps

# Check security group allows port 80
# Check EC2 public IP is correct
```

### Issue: Database connection failed
```bash
# Wait 15 seconds after starting
# Check database logs
docker-compose logs db

# Verify credentials match in .env and docker-compose.yml
```

### Issue: Permission denied errors
```bash
docker-compose exec backend chown -R www-data:www-data storage bootstrap/cache
docker-compose exec backend chmod -R 775 storage bootstrap/cache
```

### Issue: Out of memory
```bash
# Upgrade to t2.small or larger instance
# Or add swap space:
sudo dd if=/dev/zero of=/swapfile bs=1M count=2048
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

## Security Checklist

- [ ] Change all default passwords
- [ ] Set APP_DEBUG=false
- [ ] Use strong database passwords
- [ ] Setup SSL certificate
- [ ] Configure firewall rules
- [ ] Regular backups
- [ ] Keep system updated
- [ ] Use environment variables for secrets
- [ ] Restrict SSH access to your IP

## Performance Optimization

1. **Enable caching**
```bash
docker-compose exec backend php artisan config:cache
docker-compose exec backend php artisan route:cache
docker-compose exec backend php artisan view:cache
```

2. **Optimize Composer**
```bash
docker-compose exec backend composer install --optimize-autoloader --no-dev
```

3. **Use CDN for static assets**

4. **Setup Redis for caching** (optional)

## Support

For issues, check:
- Container logs: `docker-compose logs`
- Laravel logs: `backend/storage/logs/laravel.log`
- Nginx logs: `/var/log/nginx/`
