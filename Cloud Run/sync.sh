#!/bin/bash

set -e

INSTANCE="nikhil1"

SOURCE_DB="sample"
TARGET_DB="staging"

BUCKET="db-sync-bucket"

TIMESTAMP=$(date +%Y%m%d-%H%M%S)
FILE="prod_dump_${TIMESTAMP}.sql"
STAGING_FILE="staging_dump.sql"

echo "Starting export..."

gcloud sql export sql $INSTANCE gs://$BUCKET/$FILE \
--database=$SOURCE_DB \
--quiet

echo "Staging export..."
gcloud sql export sql $INSTANCE gs://$BUCKET/$STAGING_FILE \
--database=$TARGET_DB \
--quiet

echo "Export started. Waiting for completion..."

sleep 10

echo "Deleting old $TARGET_DB database ..."

gcloud sql databases delete $TARGET_DB \
--instance=$INSTANCE \
--quiet

echo "Creating new $TARGET_DB database ..."

gcloud sql databases create $TARGET_DB \
--instance=$INSTANCE \
--quiet

echo "Starting import..."

gcloud sql import sql $INSTANCE gs://$BUCKET/$FILE \
--database=$TARGET_DB \
--quiet

echo "Cleaning old backups..."

FILES=$(gsutil ls gs://$BUCKET/prod_dump_*.sql | sort -r)

COUNT=0

for FILE in $FILES
do
  COUNT=$((COUNT+1))
  
  if [ $COUNT -gt 3 ]; then
      echo "Deleting $FILE"
      gsutil rm $FILE
  fi
done

echo "Database sync completed"