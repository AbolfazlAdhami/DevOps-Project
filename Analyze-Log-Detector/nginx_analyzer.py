
import re
import sys
from collections import Counter
from urllib.parse import urlparse

SUSPICIOUS_PATHS = [
    "/k8s/secrets.yaml",
    "/.env",
    "/wp-admin",
    "/config.php",
    "/etc/passwd",
    "/.git/config",
    "/actuator/env",
]

LOG_PATTERN = re.compile(
    r'(?P<ip>\S+) \S+ \S+ '
    r'\[(?P<time>[^\]]+)\] '
    r'"(?P<method>\S+) (?P<path>\S+) (?P<protocol>[^"]+)" '
    r'(?P<status>\d{3}) (?P<size>\S+)'
)


def analyze_log(filename):
    total_requests = 0
    unique_ips = set()

    ip_counter = Counter()
    path_counter = Counter()
    suspicious_ips = Counter()
    suspicious_paths = Counter()

    with open(filename, "r", encoding="utf-8", errors="replace") as file:
        for line in file:
            match = LOG_PATTERN.search(line)

            if not match:
                continue

            data = match.groupdict()

            ip = data["ip"]
            path = urlparse(data["path"]).path
            status = int(data["status"])

            total_requests += 1
            unique_ips.add(ip)

            ip_counter[ip] += 1
            path_counter[path] += 1

            if (
                path in SUSPICIOUS_PATHS
                or any(path.startswith(p) for p in [
                    "/.env/",
                    "/.git/",
                    "/k8s/",
                    "/wp-admin/",
                ])
            ):
                suspicious_ips[ip] += 1
                suspicious_paths[path] += 1

    print("\n========== NGINX LOG REPORT ==========")

    print(f"Total Requests: {total_requests}")
    print(f"Unique IPs: {len(unique_ips)}")

    if not total_requests:
        print("No valid log entries found.")
        return

    print("\n--- Top IPs ---")
    for ip, count in ip_counter.most_common(10):
        print(f"{ip}: {count} requests")

    print("\n--- Top URLs ---")
    for path, count in path_counter.most_common(10):
        print(f"{path}: {count} requests")

    print("\n--- Suspicious Requests ---")
    print(f"Total: {sum(suspicious_ips.values())}")

    print("\n--- Suspicious IPs ---")
    for ip, count in suspicious_ips.most_common(10):
        print(f"{ip}: {count} suspicious requests")

    print("\n--- Suspicious Paths ---")
    for path, count in suspicious_paths.most_common(10):
        print(f"{path}: {count} requests")

    print("\n======================================")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 nginx_analyzer.py access.log")
        sys.exit(1)

    analyze_log(sys.argv[1])
