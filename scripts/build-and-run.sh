#!/bin/bash

# Script to build and run the OCI Object Storage App locally (No Docker)
# Usage: ./scripts/build-and-run.sh

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
JAR_FILE="target/jdbc-iam-test-1.0-SNAPSHOT.jar"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Building and Running OCI Object Storage App (Local)${NC}"
echo -e "${GREEN}========================================${NC}"

# Step 1: Maven Build
echo -e "\n${YELLOW}Step 1: Building Java project...${NC}"

# Check Java version
if ! command -v java &> /dev/null; then
    echo -e "${RED}Error: Java is not installed or not in PATH.${NC}"
    exit 1
fi

JAVA_VERSION=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2 | cut -d'.' -f1)
if [ "$JAVA_VERSION" -lt 21 ]; then
    echo -e "${RED}Error: Java 21 or higher is required. Found version $JAVA_VERSION.${NC}"
    echo -e "${YELLOW}Please set JAVA_HOME to a valid JDK 21+ installation.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Found Java version $JAVA_VERSION${NC}"

# Dynamically set JAVA_HOME if not set or if it doesn't match the java command
# This ensures Maven uses the same Java version as the 'java' command
JAVA_BIN=$(readlink -f $(command -v java))
JAVA_HOME_CANDIDATE=$(dirname $(dirname "$JAVA_BIN"))
export JAVA_HOME="$JAVA_HOME_CANDIDATE"
echo -e "${YELLOW}Setting JAVA_HOME to $JAVA_HOME${NC}"

mvn clean package -DskipTests
echo -e "${GREEN}✓ Java project built successfully${NC}"

# Step 2: Run Application
echo -e "\n${YELLOW}Step 2: Running Application...${NC}"
echo -e "${YELLOW}Note: This will fail if OKE Workload Identity is not available locally.${NC}"

# Check if OCI env vars are set, otherwise use defaults/placeholders
NAMESPACE_ENV=${OCI_NAMESPACE:-"grehmp859t0h"}
BUCKET_ENV=${OCI_BUCKET_NAME:-"sales-test-bucket"}

# Export env vars for the local process
export OCI_NAMESPACE="${NAMESPACE_ENV}"
export OCI_BUCKET_NAME="${BUCKET_ENV}"

java -jar ${JAR_FILE}

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✓ Execution Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
