#!/bin/bash

# Multi-Language Performance Comparison Benchmark Script
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=====================================${NC}"
echo -e "${BLUE}Multi-Language Performance Benchmark${NC}"
echo -e "${BLUE}=====================================${NC}"
echo ""

# Create results directory
mkdir -p /benchmark/results
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
RESULTS_DIR="/benchmark/results/${TIMESTAMP}"
mkdir -p "${RESULTS_DIR}"

# Test configuration
DURATION="30s"
THREADS=4
CONNECTIONS_LIGHT=10
CONNECTIONS_MEDIUM=100
CONNECTIONS_HEAVY=500

# Servers to test
declare -A SERVERS=(
    ["Go"]="go-server:8081"
    ["Node.js"]="nodejs-server:8082"
    ["Python"]="python-server:8083"
    ["Ruby"]="ruby-server:8084"
    ["PHP"]="php-server:8085"
)

# Endpoints to test
declare -A ENDPOINTS=(
    ["hello"]="/hello"
    ["user"]="/users/1"
    ["users"]="/users"
    ["compute"]="/compute"
)

# Function to run wrk benchmark
run_wrk() {
    local server=$1
    local endpoint=$2
    local connections=$3
    local label=$4
    local url="http://${server}${endpoint}"

    echo -e "${YELLOW}Testing: ${label} - ${url} (${connections} connections)${NC}"

    local output_file="${RESULTS_DIR}/${label}.txt"
    wrk -t${THREADS} -c${connections} -d${DURATION} --latency "${url}" > "${output_file}" 2>&1

    # Extract key metrics
    local rps=$(grep "Requests/sec:" "${output_file}" | awk '{print $2}')
    local latency_avg=$(grep "Latency" "${output_file}" | head -1 | awk '{print $2}')
    local latency_p99=$(grep "99%" "${output_file}" | awk '{print $2}')

    echo -e "${GREEN}  RPS: ${rps}, Avg Latency: ${latency_avg}, P99: ${latency_p99}${NC}"
    echo ""

    # Append to summary
    echo "${label},${rps},${latency_avg},${latency_p99}" >> "${RESULTS_DIR}/summary.csv"
}

# Initialize summary CSV
echo "Test,RPS,Avg_Latency,P99_Latency" > "${RESULTS_DIR}/summary.csv"

echo -e "${BLUE}Starting benchmark tests...${NC}"
echo ""

# Scenario 1: Light load test on /hello endpoint
echo -e "${BLUE}=== Scenario 1: Light Load (${CONNECTIONS_LIGHT} connections) ===${NC}"
for lang in "${!SERVERS[@]}"; do
    server="${SERVERS[$lang]}"
    endpoint="${ENDPOINTS[hello]}"
    run_wrk "${server}" "${endpoint}" "${CONNECTIONS_LIGHT}" "${lang}_hello_light"
done

# Scenario 2: Medium load test on /users/1 endpoint
echo -e "${BLUE}=== Scenario 2: Medium Load (${CONNECTIONS_MEDIUM} connections) ===${NC}"
for lang in "${!SERVERS[@]}"; do
    server="${SERVERS[$lang]}"
    endpoint="${ENDPOINTS[user]}"
    run_wrk "${server}" "${endpoint}" "${CONNECTIONS_MEDIUM}" "${lang}_user_medium"
done

# Scenario 3: Heavy load test on /users endpoint
echo -e "${BLUE}=== Scenario 3: Heavy Load (${CONNECTIONS_HEAVY} connections) ===${NC}"
for lang in "${!SERVERS[@]}"; do
    server="${SERVERS[$lang]}"
    endpoint="${ENDPOINTS[users]}"
    run_wrk "${server}" "${endpoint}" "${CONNECTIONS_HEAVY}" "${lang}_users_heavy"
done

# Scenario 4: CPU intensive test on /compute endpoint (lower connections)
echo -e "${BLUE}=== Scenario 4: CPU Intensive (${CONNECTIONS_MEDIUM} connections) ===${NC}"
for lang in "${!SERVERS[@]}"; do
    server="${SERVERS[$lang]}"
    endpoint="${ENDPOINTS[compute]}"
    run_wrk "${server}" "${endpoint}" "${CONNECTIONS_MEDIUM}" "${lang}_compute"
done

echo -e "${GREEN}=====================================${NC}"
echo -e "${GREEN}Benchmark Complete!${NC}"
echo -e "${GREEN}=====================================${NC}"
echo ""
echo -e "Results saved to: ${RESULTS_DIR}"
echo ""
echo -e "${BLUE}Summary:${NC}"
cat "${RESULTS_DIR}/summary.csv" | column -t -s,

# Create a simple text report
echo "Multi-Language Performance Comparison Report" > "${RESULTS_DIR}/REPORT.txt"
echo "Generated at: $(date)" >> "${RESULTS_DIR}/REPORT.txt"
echo "==========================================" >> "${RESULTS_DIR}/REPORT.txt"
echo "" >> "${RESULTS_DIR}/REPORT.txt"
cat "${RESULTS_DIR}/summary.csv" >> "${RESULTS_DIR}/REPORT.txt"

echo ""
echo -e "${GREEN}Report saved to: ${RESULTS_DIR}/REPORT.txt${NC}"
