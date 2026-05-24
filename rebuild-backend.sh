#!/bin/bash

set -e  # Exit on error
docker-compose down
docker-compose build --no-cache quantmind
docker-compose up -d
docker-compose ps
