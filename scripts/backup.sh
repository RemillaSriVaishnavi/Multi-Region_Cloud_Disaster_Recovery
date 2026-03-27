#!/bin/bash

set -e

echo "Starting backup..."

# Load env variables
source .env

TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
BACKUP_FILE="backup-$TIMESTAMP.db"
COMPRESSED_FILE="$BACKUP_FILE.gz"

# Step 1: Copy DB
cp data/primary/application.db $BACKUP_FILE

# Step 2: Compress
gzip $BACKUP_FILE

# Step 3: Create bucket if not exists
aws --endpoint-url=http://localhost:4566 s3 mb s3://$PRIMARY_BUCKET || true

# Step 4: Upload to S3
aws --endpoint-url=http://localhost:4566 s3 cp $COMPRESSED_FILE s3://$PRIMARY_BUCKET/

echo "Backup completed: $COMPRESSED_FILE"