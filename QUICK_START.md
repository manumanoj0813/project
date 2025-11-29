# ⚡ Quick Start Guide

The fastest way to get Vocal IQ up and running.

## 🐳 Docker Deployment (Easiest)

### Prerequisites
- Docker Desktop installed
- Docker Compose installed

### Steps

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd Vocal-IQ--main
   ```

2. **Create environment file**
   ```bash
   # Copy the example file
   cp env.example .env
   
   # Edit .env with your settings (optional for local development)
   # For production, you MUST change SECRET_KEY
   ```

3. **Deploy**
   ```bash
   # Linux/Mac
   chmod +x deploy.sh
   ./deploy.sh
   
   # Windows
   deploy.bat
   
   # Or manually
   docker-compose up -d --build
   ```

4. **Access the application**
   - Frontend: http://localhost:5173
   - Backend API: http://localhost:8000
   - API Docs: http://localhost:8000/docs

5. **View logs**
   ```bash
   docker-compose logs -f
   ```

6. **Stop services**
   ```bash
   docker-compose down
   ```

---

## 💻 Local Development

### Prerequisites
- Python 3.8+
- Node.js 16+
- MongoDB (running on port 27017)
- FFmpeg

### Steps

1. **Backend Setup**
   ```bash
   cd backend
   python -m venv venv
   source venv/bin/activate  # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   pip install bcrypt==4.0.1 tf-keras
   pip install --upgrade passlib[bcrypt]
   ```

2. **Backend Configuration**
   ```bash
   # Create .env file in backend directory
   echo "SECRET_KEY=your-secret-key" > .env
   echo "MONGODB_URL=mongodb://localhost:27017" >> .env
   echo "DATABASE_NAME=vocal_iq_db" >> .env
   ```

3. **Start Backend**
   ```bash
   python main.py
   # Backend runs on http://localhost:8000
   ```

4. **Frontend Setup** (in a new terminal)
   ```bash
   cd frontend
   npm install
   ```

5. **Frontend Configuration**
   ```bash
   # Create .env file in frontend directory
   echo "VITE_API_BASE_URL=http://localhost:8000" > .env
   ```

6. **Start Frontend**
   ```bash
   npm run dev
   # Frontend runs on http://localhost:5173
   ```

---

## 🌐 Production Deployment

For production deployment, see [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions.

### Quick Production Checklist

- [ ] Change `SECRET_KEY` to a strong random value
- [ ] Set `ALLOWED_ORIGINS` to your actual domain(s)
- [ ] Configure MongoDB with authentication
- [ ] Set up SSL/HTTPS
- [ ] Configure SMTP for email features
- [ ] Set up backups
- [ ] Configure firewall
- [ ] Set up monitoring

---

## 🆘 Troubleshooting

### Docker Issues

**Port already in use:**
```bash
# Find and kill process
# Linux/Mac
lsof -ti:8000 | xargs kill -9
lsof -ti:5173 | xargs kill -9

# Windows
netstat -ano | findstr :8000
taskkill /PID <PID> /F
```

**Container won't start:**
```bash
docker-compose logs backend
docker-compose logs frontend
docker-compose down
docker-compose up -d --build
```

### Local Development Issues

**Backend won't start:**
- Check MongoDB is running: `mongosh mongodb://localhost:27017`
- Check Python version: `python --version` (should be 3.8+)
- Reinstall dependencies: `pip install -r requirements.txt`

**Frontend won't start:**
- Check Node version: `node --version` (should be 16+)
- Clear cache: `rm -rf node_modules package-lock.json && npm install`
- Check API URL in `.env`: `VITE_API_BASE_URL=http://localhost:8000`

---

## 📚 More Information

- **Full Deployment Guide**: [DEPLOYMENT.md](DEPLOYMENT.md)
- **Project README**: [README.md](README.md)
- **API Documentation**: http://localhost:8000/docs (when backend is running)

---

**Need Help?** Check the troubleshooting section in [DEPLOYMENT.md](DEPLOYMENT.md) or [README.md](README.md).

