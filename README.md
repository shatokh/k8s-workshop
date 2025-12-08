# K8s Workshop

A minimal microservice project for learning Docker, Go, Redis, and Vanilla JS frontend, preparing for Kubernetes and Helm deployment.

---

## Project Overview

**K8s Workshop** consists of:

* **Go REST API** — custom backend service with session storage in Redis.
* **Vanilla JS frontend** — dark-themed UI interacting with the API via `fetch`.
* **Redis** — session storage, runs in a container.

Later, we will expand this project to Kubernetes with Helm charts, PostgreSQL, Podinfo, and umbrella charts.

---

## Project Structure

```
k8s-workshop/
├── services/
│   ├── api/           # Go backend service
│   │   ├── cmd/main.go
│   │   ├── Dockerfile
│   │   └── ...
│   └── frontend/      # Vanilla JS frontend
│       ├── public/
│       ├── src/main.js
│       └── Dockerfile
├── docker-compose.yml
└── README.md
```

---

## Prerequisites

Make sure you have installed on your machine:

* **Docker Desktop** (Windows or Linux) with **Linux containers** enabled
* **PowerShell** or **cmd** for running commands
* Ports **8080** (API) and **3000** (frontend) are free

---

## 1. Build and Run Locally with Docker Compose

From the project root:

```powershell
# Build all images and start containers
docker-compose up --build
```

This command will:

* Build `k8s-workshop-api` and `k8s-workshop-frontend` images
* Start **Redis**, **API**, and **frontend** containers
* Create a Docker network `k8s-net` for inter-service communication

---

### 2. Access Services

* **Frontend**: [http://localhost:3000](http://localhost:3000)
* **API ping endpoint**: [http://localhost:8080/ping](http://localhost:8080/ping)
* **API health check**: [http://localhost:8080/healthz](http://localhost:8080/healthz)

**Frontend button functionality**:

* Click **Check API** → fetches `/ping` from API and displays result in `<pre>`

---

### 3. Docker Commands (Optional)

#### Stop and remove containers:

```powershell
docker-compose down
```

#### Build a single image manually:

```powershell
# Backend API
cd services/api
docker build -t k8s-workshop-api .

# Frontend
cd ../frontend
docker build -t k8s-workshop-frontend .
```

#### Run a container manually:

```powershell
# Redis
docker run -d --name k8s-redis --network k8s-net redis:7

# API
docker run -d --name k8s-api --network k8s-net -p 8080:8080 k8s-workshop-api

# Frontend
docker run -d --name frontend --network k8s-net -p 3000:80 k8s-workshop-frontend
```

---

### 4. Troubleshooting

* **Port already in use** → check which process occupies it:

```powershell
netstat -ano | findstr :8080
```

Kill the process:

```powershell
taskkill /PID <PID> /F
```

* **Docker engine not running** → restart Docker Desktop and make sure **Linux containers** mode is active.

---

### 5. Next Steps

Once the local Docker Compose stack is working:

* Prepare a **Kubernetes cluster** with `kind`
* Create **Helm charts** for API and frontend
* Integrate Redis and later PostgreSQL via Helm charts
* Combine everything under an **umbrella-chart**
* Add GitHub Actions CI/CD pipeline to automate builds and test deploys

---

## Author

Varkan — K8s Workshop Learning Project
