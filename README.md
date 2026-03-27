# Multi-Region Cloud Disaster Recovery Automation Framework

## Overview

This project implements a **multi-region, active-passive disaster recovery (DR) system** for a stateful web application.

It simulates real-world cloud disaster recovery using:

- Docker & Docker Compose
- LocalStack (AWS cloud simulation)
- Flask application with SQLite database
- Shell scripting for automation
- Terraform for Infrastructure as Code (IaC)

The system ensures **high availability, data durability, and automated failover**.

## Architecture

- **Primary Region**
  - Flask App (Port 5001)
  - SQLite Database
  - LocalStack (S3 for backups)

- **DR Region**
  - Flask App (Port 5002)
  - Restored SQLite Database
  - LocalStack (S3 for replicated backups)

### Workflow

1. User writes data to Primary App
2. Backup script stores DB in S3 (Primary)
3. Replication script copies backup to DR S3
4. On failure:
   - DR script restores DB
   - Starts DR app
   - Switches traffic to DR


## Features

- Automated database backup and compression
- Cross-region storage replication
- Automated failover orchestration
- Health checks and validation
- Infrastructure as Code using Terraform
- Fully containerized environment


## Project Structure

```
.
├── app/                     # Flask application
│   ├── app.py
│   ├── Dockerfile
│   └── requirements.txt
│
├── scripts/                 # Automation scripts
│   ├── backup.sh
│   ├── replicate_storage.sh
│   ├── replicate_compute.sh
│   └── dr.sh
│
├── iac/                     # Terraform IaC
│   └── main.tf
│
├── data/                    # Database storage
│   ├── primary/
│   └── dr/
│
├── docker-compose.yml
├── .env
├── .env.example
├── DR_METRICS.md
└── README.md
```

## Setup Instructions

### 1️. Clone the Repository

```bash
git clone <your-repo-url>
cd <repo-name>
```
### 2️. Create Environment File

```bash
cp .env.example .env
```
### 3️. Start the System

```bash
docker-compose up -d --build
```
### 4️. Verify Primary Application

```bash
curl http://localhost:5001/health
```

## Running the Simulation

### Step 1: Write Data

```bash
curl -X POST http://localhost:5001/write
```
### Step 2: Backup Database

```bash
./scripts/backup.sh
```
### Step 3: Replicate to DR

```bash
./scripts/replicate_storage.sh
```
### Step 4: Simulate Failure

```bash
docker-compose stop primary_app
```
### Step 5: Trigger Failover

```bash
./scripts/dr.sh --failover
```
### Step 6: Verify DR Application

```bash
curl http://localhost:5002/data
```

## Failover Process

The failover script performs:

1. Detects primary failure
2. Retrieves latest backup from DR storage
3. Restores SQLite database
4. Starts DR application
5. Verifies application health
6. Outputs new active endpoint


## Disaster Recovery Metrics

Detailed metrics are documented in:

```bash
DR_METRICS.md
```

Includes:

* Recovery Time Objective (RTO)
* Recovery Point Objective (RPO)
* Failover performance analysis


## Infrastructure as Code

Terraform is used to define:

* Primary S3 bucket
* DR S3 bucket

To deploy:

```bash
cd iac
terraform init
terraform apply -auto-approve
```

## Known Limitations

* Backup is manually triggered (not scheduled)
* No real DNS failover (simulated locally)
* Uses SQLite instead of distributed database
* LocalStack is used instead of real AWS


## Security Considerations

* No hardcoded credentials
* Environment variables used for configuration
* Least-privilege concept simulated


## Conclusion

This project demonstrates a complete **disaster recovery lifecycle**, including:

* Backup
* Replication
* Failover
* Restoration

It simulates production-grade DR strategies used in modern cloud systems.
