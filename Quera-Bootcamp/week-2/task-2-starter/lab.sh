#!/usr/bin/env bash
set -euo pipefail
source_dir=$(cd -- "$(dirname -- "$0")" && pwd)
state=/run/qbc14-week02
s=qbcw2-server
c=qbcw2-client
addr=192.0.2.10

if [[ $EUID != 0 ]]; then
    echo "Run inside the disposable Ubuntu lab with sudo." >&2
    exit 2
fi

destroy() {
    if [[ ! -f "$state/owned" ]]; then return; fi
    for ns in "$s" "$c"; do
        pids=$(ip netns pids "$ns" 2>/dev/null || true)
        if [[ -n "$pids" ]]; then
            printf '%s\n' "$pids" | xargs -r kill -TERM -- 2>/dev/null || true
            sleep 0.2
            pids=$(ip netns pids "$ns" 2>/dev/null || true)
            if [[ -n "$pids" ]]; then
                printf '%s\n' "$pids" | xargs -r kill -KILL -- 2>/dev/null || true
            fi
        fi
        ip netns delete "$ns" 2>/dev/null || true
    done
    rm -f -- "/etc/netns/$c/resolv.conf"
    rmdir -- "/etc/netns/$c" 2>/dev/null || true
    rm -rf -- "$state"
}
run_server() {
    local label=$1
    shift
    ip netns exec "$s" "$@" > "$state/$label.log" 2>&1 &
    local pid=$!
    printf '%s\n' "$pid" > "$state/$label.pid"
    sleep 0.3
    if ! kill -0 "$pid" 2>/dev/null; then
        cat "$state/$label.log" >&2
        return 1
    fi
}
configure_dns() {
    local target=$1
    run_server dns dnsmasq --keep-in-foreground --conf-file=/dev/null --pid-file= \
        --bind-interfaces --listen-address="$addr" --no-resolv --no-hosts \
        --local=/week2.test/ --host-record="queue.week2.test,$target" --local-ttl=0
}
setup() {
    local exercise=$1
    case "$exercise" in a|b|c|workshop) ;; *) return 2 ;; esac
    destroy
    if [[ -e "$state" || -e "/etc/netns/$c" ]] ||
        ip netns list | awk '{print $1}' | grep -qxE "$s|$c"; then
        echo "Lab names are already in use." >&2
        return 1
    fi
    install -d -m 0755 "$state"
    touch "$state/owned"
    printf '%s\n' "$exercise" > "$state/exercise"
    cp -a /etc/ufw "$state/ufw"
    cp /etc/default/ufw "$state/ufw-default"
    trap 'destroy' ERR
    ip netns add "$s"
    ip netns add "$c"
    ip link add qbcw2-s netns "$s" type veth peer name qbcw2-c netns "$c"
    ip -n "$s" addr add "$addr/26" dev qbcw2-s
    ip -n "$c" addr add 192.0.2.20/26 dev qbcw2-c
    ip -n "$c" addr add 192.0.2.30/26 dev qbcw2-c
    ip -n "$s" link set lo up
    ip -n "$c" link set lo up
    ip -n "$s" link set qbcw2-s up
    ip -n "$c" link set qbcw2-c up
    mkdir -p "/etc/netns/$c"
    printf 'nameserver %s\noptions timeout:1 attempts:1\n' "$addr" > "/etc/netns/$c/resolv.conf"
    if [[ $exercise == workshop ]]; then
        configure_dns 192.0.2.11
    else
        configure_dns "$addr"
    fi
    case "$exercise" in
        a|b|workshop) run_server app python3 "$source_dir/app.py" --bind "$addr" --port 8080 ;;
        c) run_server app python3 "$source_dir/app.py" ;;
    esac
    if [[ $exercise == b ]]; then
        install -d -m 0755 /run/sshd
        ssh-keygen -q -t ed25519 -N '' -f "$state/sshd_key"
        ssh-keygen -lf "$state/sshd_key.pub"
    fi
    if [[ $exercise == c ]]; then
        install -d -m 0700 "$state/ca"
        openssl req -x509 -newkey rsa:2048 -noenc -days 7 \
            -subj '/CN=QBC14 Week 2 disposable lab CA' \
            -addext 'basicConstraints=critical,CA:TRUE' \
            -addext 'keyUsage=critical,keyCertSign,cRLSign' \
            -keyout "$state/ca/ca.key" -out "$state/ca.crt" 2> "$state/ca/openssl.log"
    fi
    trap - ERR
    printf 'Lab %s ready. Server %s, client 192.0.2.20 and 192.0.2.30.\n' "$exercise" "$addr"
}
case "${1:-}" in
    setup) setup "${2:?Exercise a, b, c, or workshop required}" ;;
    down) destroy ;;
    dns-repair)
        test "$(cat "$state/exercise")" = workshop
        pid=$(cat "$state/dns.pid")
        ip netns pids "$s" | grep -qx "$pid"
        kill -TERM "$pid"
        for attempt in {1..30}; do
            if ! ip netns pids "$s" | grep -qx "$pid"; then break; fi
            sleep 0.1
        done
        configure_dns "$addr"
        ;;
    firewall)
        shift
        test -f "$state/owned"
        ip netns exec "$s" unshare --mount --propagation private bash -euc '
            state=$1
            shift
            mount --bind "$state/ufw" /etc/ufw
            mount --bind "$state/ufw-default" /etc/default/ufw
            exec ufw "$@"
        ' qbc-firewall "$state" "$@"
        ;;
    *) echo "Usage: sudo bash lab.sh setup {a|b|c|workshop} or down" >&2; exit 2 ;;
esac
