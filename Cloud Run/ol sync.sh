#!/bin/bash

set -e

echo "Starting database sync..."

echo "Exporting production database..."

gcloud sql export sql nikhil1 gs://db-sync-bucket/prod_dump.sql --database=sample --clean

echo "Importing dump into staging database..."

gcloud sql import sql nikhil1 gs://db-sync-bucket/prod_dump.sql --database=staging --quiet

echo "Database sync completed!"