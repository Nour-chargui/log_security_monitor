#!/bin/bash

# Linux Log Security Monitor
# Author: Expert Assistant
# Description: Analyzes /var/log/auth.log for security threats.

# --- Configuration ---
LOG_FILE="/var/log/auth.log"
THRESHOLD=10
REPORT_FILE="security_report_$(date +%Y%m%d_%H%M%S).txt"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# --- Functions ---

print_header() {
    echo -e "${BLUE}==================================================${NC}"
    echo -e "${BLUE}       Linux Log Security Monitor (SOC Tool)      ${NC}"
    echo -e "${BLUE}==================================================${NC}"
    echo -e "Target Log: $LOG_FILE"
    echo -e "Timestamp: $(date)"
    echo ""
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
       echo -e "${YELLOW}Warning: This script is not running as root. It may not be able to read $LOG_FILE directly.${NC}"
    fi
}

check_file() {
    if [[ ! -f "$LOG_FILE" ]]; then
        echo -e "${RED}Error: Log file $LOG_FILE not found!${NC}"
        exit 1
    fi
}

analyze_failed_logins() {
    echo -e "${YELLOW}[*] Analyzing Failed Login Attempts...${NC}"
    
    # Extract failed attempts
    failed_attempts=$(grep "Failed password" "$LOG_FILE" | wc -l)
    echo -e "Total Failed Logins: ${RED}$failed_attempts${NC}"
    
    # Top offending IPs
    echo -e "\nTop 10 Offending IPs (Failed Attempts):"
    echo "----------------------------------------"
    grep "Failed password" "$LOG_FILE" | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | head -n 10 | while read count ip; do
        if [[ $count -gt $THRESHOLD ]]; then
            echo -e "${RED}[ALERT]${NC} $ip: $count attempts"
        else
            echo -e "        $ip: $count attempts"
        fi
    done
}

analyze_successful_logins() {
    echo -e "\n${YELLOW}[*] Analyzing Successful Login Attempts...${NC}"
    success_attempts=$(grep "Accepted password" "$LOG_FILE" | wc -l)
    echo -e "Total Successful Logins: ${GREEN}$success_attempts${NC}"
    
    echo -e "\nRecent Successful Logins:"
    echo "-------------------------"
    grep "Accepted password" "$LOG_FILE" | tail -n 5 | awk '{print $1, $2, $3, "User:", $9, "from", $11}'
}

detect_brute_force() {
    echo -e "\n${YELLOW}[*] Detecting Brute Force Patterns...${NC}"
    # Look for many failures in a short time (e.g., same IP, same minute)
    grep "Failed password" "$LOG_FILE" | awk '{print $1, $2, substr($3, 1, 5), $(NF-3)}' | sort | uniq -c | sort -nr | head -n 5 | while read count month day time ip; do
        if [[ $count -gt 5 ]]; then
            echo -e "${RED}[CRITICAL]${NC} Brute force suspected from $ip at $month $day $time ($count attempts in one minute)"
        fi
    done
}

generate_report() {
    {
        echo "LOG SECURITY REPORT"
        echo "==================="
        echo "Generated: $(date)"
        echo "Log File: $LOG_FILE"
        echo ""
        echo "--- Failed Logins ---"
        grep "Failed password" "$LOG_FILE" | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr
        echo ""
        echo "--- Successful Logins ---"
        grep "Accepted password" "$LOG_FILE" | awk '{print $1, $2, $3, $9, $11}'
    } > "$REPORT_FILE"
    echo -e "\n${GREEN}[+] Report exported to: $REPORT_FILE${NC}"
}

# --- Main Execution ---

# Check if a log file was passed as an argument
if [[ $# -eq 1 ]]; then
    LOG_FILE=$1
fi

print_header
check_file
check_root

analyze_failed_logins
analyze_successful_logins
detect_brute_force
generate_report

echo -e "\n${BLUE}Analysis Complete.${NC}"
