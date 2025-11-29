# 🚀 Vocal IQ Deployment Guide

This guide covers multiple deployment options for the Vocal IQ platform.

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Deployment Options](#deployment-options)
   - [Option 1: Docker Deployment (Recommended)](#option-1-docker-deployment-recommended)
   - [Option 2: Traditional VPS/Server Deployment](#option-2-traditional-vpsserver-deployment)
   - [Option 3: Cloud Platform Deployment](#option-3-cloud-platform-deployment)
3. [Environment Variables](#environment-variables)
4. [Post-Deployment](#post-deployment)
5. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Services
- **MongoDB** (version 4.4+)
- **Python** (3.8+)
- **Node.js** (16+)
- **FFmpeg** (for audio processing)

### Optional Services
- **SMTP Server** (for email features - password reset, OTP)
- **Reverse Proxy** (Nginx or Caddy) for production

---

## Deployment Options

### Option 1: Docker Deployment (Recommended)

The easiest way to deploy the entire stack using Docker Compose.

#### Step 1: Clone and Navigate
```bash
git clone <your-repo-url>
cd Vocal-IQ--main
```

#### Step 2: Configure Environment Variables

Create `.env` file in the root directory:
```bash
# Backend Environment Variables
SECRET_KEY=your-super-secret-key-change-this-in-production
MONGODB_URL=mongodb://mongodb:27017
DATABASE_NAME=vocal_iq_db
ALLOWED_ORIGINS=http://localhost:5173,https://yourdomain.com

# SMTP Configuration (Optional)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
FROM_EMAIL=your-email@gmail.com
RESET_URL_BASE=https://yourdomain.com

# Frontend Environment Variables
VITE_API_BASE_URL=http://localhost:8000
```

#### Step 3: Build and Start
```bash
docker-compose up -d --build
```

#### Step 4: Verify Deployment
- Frontend: http://localhost:5173
- Backend API: http://localhost:8000
- API Docs: http://localhost:8000/docs

#### Step 5: Stop Services
```bash
docker-compose down
```

#### Step 6: View Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f mongodb
```

---

### Option 2: Traditional VPS/Server Deployment

Deploy on a VPS (DigitalOcean, AWS EC2, Linode, etc.) or dedicated server.

#### Step 1: Server Setup

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Python 3.8+
sudo apt install python3 python3-pip python3-venv -y

# Install Node.js 16+
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Install FFmpeg
sudo apt install ffmpeg -y

# Install MongoDB
wget -qO - https://www.mongodb.org/static/pgp/server-6.0.asc | sudo apt-key add -
echo "deb [ arch=amd64,arm64 ] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/6.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-6.0.list
sudo apt update
sudo apt install -y mongodb-org
sudo systemctl start mongod
sudo systemctl enable mongod
```

#### Step 2: Backend Deployment

```bash
# Navigate to backend directory
cd backend

# Create virtual environment
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Fix dependencies (if needed)
pip install bcrypt==4.0.1 tf-keras
pip install --upgrade passlib[bcrypt]

# Create .env file
cat > .env << EOF
SECRET_KEY=$(openssl rand -hex 32)
MONGODB_URL=mongodb://localhost:27017
DATABASE_NAME=vocal_iq_db
ALLOWED_ORIGINS=http://localhost:5173,https://yourdomain.com
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
FROM_EMAIL=your-email@gmail.com
RESET_URL_BASE=https://yourdomain.com
EOF

# Test the backend
python main.py
```

#### Step 3: Backend as Systemd Service

Create `/etc/systemd/system/vocal-iq-backend.service`:

```ini
[Unit]
Description=Vocal IQ Backend API
After=network.target mongod.service

[Service]
Type=simple
User=www-data
WorkingDirectory=/path/to/Vocal-IQ--main/backend
Environment="PATH=/path/to/Vocal-IQ--main/backend/venv/bin"
ExecStart=/path/to/Vocal-IQ--main/backend/venv/bin/python main.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable vocal-iq-backend
sudo systemctl start vocal-iq-backend
sudo systemctl status vocal-iq-backend
```

#### Step 4: Frontend Deployment

```bash
# Navigate to frontend directory
cd frontend

# Install dependencies
npm install

# Create .env file
cat > .env << EOF
VITE_API_BASE_URL=http://localhost:8000
EOF

# Build for production
npm run build

# The build output will be in the 'dist' directory
```

#### Step 5: Serve Frontend with Nginx

Install Nginx:
```bash
sudo apt install nginx -y
```

Create `/etc/nginx/sites-available/vocal-iq`:

```nginx
server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com;

    # Frontend
    location / {
        root /path/to/Vocal-IQ--main/frontend/dist;
        try_files $uri $uri/ /index.html;
    }

    # Backend API
    location /api {
        proxy_pass http://localhost:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        
        # Increase timeouts for large file uploads
        proxy_read_timeout 900s;
        proxy_connect_timeout 900s;
        proxy_send_timeout 900s;
        
        # Increase body size for audio uploads
        client_max_body_size 500M;
    }

    # Backend direct access (for API docs)
    location /docs {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

Enable site:
```bash
sudo ln -s /etc/nginx/sites-available/vocal-iq /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

#### Step 6: SSL Certificate (Let's Encrypt)

```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com
```

---

### Option 3: Cloud Platform Deployment

#### Railway

1. **Create Railway Account**: https://railway.app
2. **Create New Project**
3. **Add MongoDB Service**: Add MongoDB from Railway's template
4. **Deploy Backend**:
   - Connect GitHub repo
   - Set root directory to `backend`
   - Add environment variables
   - Railway will auto-detect Python and install dependencies
5. **Deploy Frontend**:
   - Add another service
   - Set root directory to `frontend`
   - Build command: `npm install && npm run build`
   - Start command: `npm run preview` (or use static file serving)
   - Add environment variable: `VITE_API_BASE_URL=<your-backend-url>`

#### Heroku

**Backend:**
```bash
cd backend
heroku create vocal-iq-backend
heroku addons:create mongolab:sandbox
heroku config:set SECRET_KEY=$(openssl rand -hex 32)
heroku config:set ALLOWED_ORIGINS=https://your-frontend-url.herokuapp.com
git push heroku main
```

**Frontend:**
```bash
cd frontend
heroku create vocal-iq-frontend --buildpack https://github.com/mars/create-react-app-buildpack.git
heroku config:set VITE_API_BASE_URL=https://vocal-iq-backend.herokuapp.com
git push heroku main
```

#### AWS (EC2 + RDS)

1. **Launch EC2 Instance** (Ubuntu 22.04)
2. **Create MongoDB Atlas Cluster** (or use DocumentDB)
3. **Follow Option 2** (Traditional VPS Deployment)
4. **Configure Security Groups**:
   - Port 80 (HTTP)
   - Port 443 (HTTPS)
   - Port 22 (SSH)
   - Port 8000 (Backend - optional, use Nginx proxy)

#### DigitalOcean App Platform

1. **Create App**: https://cloud.digitalocean.com/apps
2. **Add Components**:
   - **Backend**: Python service, source: `backend/`
   - **Frontend**: Static site, source: `frontend/dist/`
   - **Database**: Managed MongoDB
3. **Configure Environment Variables**
4. **Deploy**

---

## Environment Variables

### Backend (.env)

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `SECRET_KEY` | JWT secret key | `your-super-secret-key` | ✅ Yes |
| `MONGODB_URL` | MongoDB connection string | `mongodb://localhost:27017` | ✅ Yes |
| `DATABASE_NAME` | Database name | `vocal_iq_db` | No |
| `ALLOWED_ORIGINS` | CORS allowed origins (comma-separated) | `*` | No |
| `SMTP_HOST` | SMTP server host | - | No |
| `SMTP_PORT` | SMTP server port | `587` | No |
| `SMTP_USER` | SMTP username | - | No |
| `SMTP_PASS` | SMTP password | - | No |
| `FROM_EMAIL` | From email address | `no-reply@vocal-iq.local` | No |
| `RESET_URL_BASE` | Password reset base URL | `http://localhost:5173` | No |

### Frontend (.env)

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `VITE_API_BASE_URL` | Backend API URL | `http://localhost:8000` | ✅ Yes |

---

## Post-Deployment

### 1. Verify Services

```bash
# Check backend
curl http://localhost:8000/test

# Check frontend
curl http://localhost:5173

# Check MongoDB
mongosh --eval "db.adminCommand('ping')"
```

### 2. Create Admin User

Register through the frontend or use the API:

```bash
curl -X POST http://localhost:8000/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "email": "admin@example.com",
    "password": "secure-password",
    "is_admin": true
  }'
```

### 3. Monitor Logs

```bash
# Backend logs (systemd)
sudo journalctl -u vocal-iq-backend -f

# Nginx logs
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# MongoDB logs
sudo tail -f /var/log/mongodb/mongod.log
```

### 4. Set Up Backups

**MongoDB Backup:**
```bash
# Create backup script
cat > /usr/local/bin/backup-mongodb.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/backups/mongodb"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR
mongodump --out $BACKUP_DIR/$DATE
# Keep only last 7 days
find $BACKUP_DIR -type d -mtime +7 -exec rm -rf {} +
EOF

chmod +x /usr/local/bin/backup-mongodb.sh

# Add to crontab (daily at 2 AM)
crontab -e
# Add: 0 2 * * * /usr/local/bin/backup-mongodb.sh
```

---

## Troubleshooting

### Backend Issues

**Issue: Port 8000 already in use**
```bash
# Find process
sudo lsof -i :8000
# Kill process
sudo kill -9 <PID>
```

**Issue: MongoDB connection failed**
```bash
# Check MongoDB status
sudo systemctl status mongod
# Restart MongoDB
sudo systemctl restart mongod
# Check connection
mongosh mongodb://localhost:27017
```

**Issue: Dependencies missing**
```bash
cd backend
source venv/bin/activate
pip install -r requirements.txt
pip install bcrypt==4.0.1 tf-keras
```

### Frontend Issues

**Issue: Build fails**
```bash
cd frontend
rm -rf node_modules package-lock.json
npm install
npm run build
```

**Issue: API connection failed**
- Check `VITE_API_BASE_URL` environment variable
- Verify backend is running
- Check CORS settings in backend

### Docker Issues

**Issue: Container won't start**
```bash
# Check logs
docker-compose logs backend
docker-compose logs frontend

# Rebuild
docker-compose down
docker-compose up -d --build
```

**Issue: MongoDB connection in Docker**
- Verify `MONGODB_URL` in `.env` uses `mongodb://mongodb:27017` (service name)
- Check MongoDB container is running: `docker-compose ps`

### Performance Issues

**Issue: Slow audio processing**
- Ensure FFmpeg is installed
- Check system resources (CPU, RAM)
- Consider using a larger Whisper model for better accuracy (slower)

**Issue: High memory usage**
- Normal: 200-400 MB during analysis
- If higher, restart backend service
- Check for memory leaks in logs

---

## Security Checklist

- [ ] Change `SECRET_KEY` to a strong random value
- [ ] Set `ALLOWED_ORIGINS` to your actual domain(s)
- [ ] Enable HTTPS/SSL
- [ ] Configure firewall (only allow necessary ports)
- [ ] Use strong MongoDB credentials
- [ ] Enable MongoDB authentication
- [ ] Set up regular backups
- [ ] Keep dependencies updated
- [ ] Monitor logs for suspicious activity
- [ ] Use environment variables (never commit secrets)

---

## Support

For issues or questions:
1. Check the [README.md](README.md) troubleshooting section
2. Review logs for error messages
3. Check GitHub issues (if applicable)
4. Contact the development team

---

**Last Updated:** 2025-01-XX
**Version:** 2.0

