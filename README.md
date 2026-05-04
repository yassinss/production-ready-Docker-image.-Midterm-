# 🐳 Docker Portfolio App

A production-ready static portfolio site served by **Nginx**, built with a **multi-stage Docker build**.

**Author:** Yassin Aly  
**Email:** yassin.aly.1@iliauni.edu.ge  
**University:** Iliauni

---

## 📁 Project Structure

```
.
├── Dockerfile           # Multi-stage build definition
├── .dockerignore
├── .gitignore
├── app/
│   └── index.html       # Portfolio page (source asset)
└── nginx/
    └── nginx.conf       # Custom Nginx server config
```

---

## 🏗️ How the Multi-Stage Build Works

| Stage | Base Image | Purpose |
|-------|-----------|---------|
| `builder` | `alpine:3.19` | Copies & validates source assets |
| `production` | `nginx:1.25-alpine` | Serves only the validated assets |

The final image contains **no build tools** — only Nginx and the static files.

---

## 🚀 Quick Start

### Pull from Docker Hub
```bash
# Latest (v2)
docker pull yassinaly/portfolio:v2

# Specific version
docker pull yassinaly/portfolio:v1
```

### Run locally
```bash
docker run -d -p 8080:80 --name portfolio yassinaly/portfolio:v2
# Open http://localhost:8080
```

### Build from source
```bash
docker build -t yassinaly/portfolio:v2 .
docker run -d -p 8080:80 yassinaly/portfolio:v2
```

---

## ✅ Requirements Met

- [x] **Multi-stage build** — `builder` + `production` stages
- [x] **Non-root user** — Nginx workers run as `nginx` user
- [x] **Labels** — author, version, description, maintainer
- [x] **Exposed port** — Port `80`
- [x] **Optimized final image** — `nginx:1.25-alpine` (~40 MB)
- [x] **Health check** — HTTP probe every 30s
- [x] **Security headers** — X-Frame-Options, XSS protection, etc.

---

## 🐋 Docker Hub

[https://hub.docker.com/r/yassinaly/portfolio](https://hub.docker.com/r/yassinaly/portfolio)

| Tag | Description |
|-----|-------------|
| `v1` | Initial version |
| `v2` | Current — improved layout & health check |
| `latest` | Points to `v2` |

---

## 🛠️ Push Commands (reference)

```bash
docker login

# Tag and push v1
docker build -t yassinaly/portfolio:v1 .
docker push yassinaly/portfolio:v1

# Tag and push v2 + latest
docker build -t yassinaly/portfolio:v2 -t yassinaly/portfolio:latest .
docker push yassinaly/portfolio:v2
docker push yassinaly/portfolio:latest
```
