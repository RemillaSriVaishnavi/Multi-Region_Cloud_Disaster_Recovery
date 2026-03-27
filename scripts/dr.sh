#!/bin/bash

set -e

source .env

if [ "$1" != "--failover" ]; then
  echo "Usage: ./scripts/dr.sh --failover"
  exit 1
fi

echo "Starting failover..."

# Step 1: Check primary health
if curl -f http://localhost:5001/health; then
  echo "Primary is still healthy. Aborting failover."
  exit 1
else
  echo "Primary is DOWN. Proceeding..."
fi

# Step 2: Get latest backup from DR bucket
LATEST_FILE=$(aws --endpoint-url=http://localhost:4567 s3 ls s3://$DR_BUCKET/ | sort | tail -n 1 | awk '{print $4}')

echo "Restoring from: $LATEST_FILE"

aws --endpoint-url=http://localhost:4567 s3 cp s3://$DR_BUCKET/$LATEST_FILE .

# Step 3: Decompress
gunzip -f $LATEST_FILE

DB_FILE=$(echo $LATEST_FILE | sed 's/.gz//')

# Step 4: Restore DB
cp $DB_FILE data/dr/application.db

echo "Database restored"

# Step 5: Start DR app
docker-compose up -d dr_app

# Step 6: Wait for health
echo "Waiting for DR app..."

sleep 5

curl -f http://localhost:5002/health

echo "DR app is healthy"

# Step 7: Output new endpoint
echo "New active endpoint: http://localhost:5002"