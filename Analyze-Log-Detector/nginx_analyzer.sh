
#!/usr/bin/env bash

LOG_FILE="${1:-access.log}"

if [[ ! -f "$LOG_FILE" ]]; then
    echo "Error: Log file not found: $LOG_FILE"
    exit 1
fi

echo "======================================"
echo "       NGINX ACCESS LOG ANALYZER"
echo "======================================"

# Total requests
TOTAL=$(wc -l < "$LOG_FILE")
echo
echo "Total Requests: $TOTAL"

# Unique IPs
UNIQUE_IPS=$(awk '{print $1}' "$LOG_FILE" | sort -u | wc -l)
echo "Unique IPs: $UNIQUE_IPS"

echo
echo "========== TOP 10 IPs =========="
awk '{print $1}' "$LOG_FILE" |
sort |
uniq -c |
sort -nr |
head -10

echo
echo "========== TOP 10 URLS =========="
awk -F'"' 'NF >= 2 {
    split($2, request, " ")
    if (request[2] != "") print request[2]
}' "$LOG_FILE" |
sort |
uniq -c |
sort -nr |
head -10

echo
echo "========== SUSPICIOUS REQUESTS =========="

SUSPICIOUS_PATHS=(
    "/k8s/secrets.yaml"
    "/.env"
    "/wp-admin"
    "/config.php"
    "/etc/passwd"
    "/.git/config"
    "/actuator/env"
)

SUSPICIOUS_FILE=$(mktemp)

trap 'rm -f "$SUSPICIOUS_FILE"' EXIT

for path in "${SUSPICIOUS_PATHS[@]}"; do
    awk -F'"' -v p="$path" '
        NF >= 2 {
            split($2, request, " ")
            if (request[2] == p || index(request[2], p "/") == 1)
                print $0
        }
    ' "$LOG_FILE" >> "$SUSPICIOUS_FILE"
done

SUSPICIOUS_COUNT=$(wc -l < "$SUSPICIOUS_FILE")

echo "Suspicious Requests: $SUSPICIOUS_COUNT"

echo
echo "========== TOP SUSPICIOUS IPs =========="

awk '{print $1}' "$SUSPICIOUS_FILE" |
sort |
uniq -c |
sort -nr |
head -10

echo
echo "========== SUSPICIOUS URLS =========="

awk -F'"' 'NF >= 2 {
    split($2, request, " ")
    print request[2]
}' "$SUSPICIOUS_FILE" |
sort |
uniq -c |
sort -nr

echo
echo "======================================"
echo "Analysis completed."