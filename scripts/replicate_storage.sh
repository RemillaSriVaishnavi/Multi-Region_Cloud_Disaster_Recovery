#!/bin/bash

set -e

echo "Starting replication..."

source .env

# Create DR bucket if not exists
aws --endpoint-url=http://localhost:4567 s3 mb s3://$DR_BUCKET || true

# Get latest file
LATEST_FILE=$(aws --endpoint-url=http://localhost:4566 s3 ls s3://$PRIMARY_BUCKET/ | sort | tail -n 1 | awk '{print $4}')

echo "Latest backup: $LATEST_FILE"

# Download from primary
aws --endpoint-url=http://localhost:4566 s3 cp s3://$PRIMARY_BUCKET/$LATEST_FILE .

# Upload to DR
aws --endpoint-url=http://localhost:4567 s3 cp $LATEST_FILE s3://$DR_BUCKET/

echo "Replication completed"