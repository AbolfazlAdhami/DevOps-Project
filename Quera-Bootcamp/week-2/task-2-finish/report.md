# گزارش دسترسی SSH و فایروال
256 SHA256:hj3TiJ5FbOkr+tPDkGGVXFy4vsYXOS/9SoxUgvfc+JE root@qbc14-week2 (ED25519)
Lab b ready. Server 192.0.2.10, client 192.0.2.20 and 192.0.2.30.
# 192.0.2.10:22 SSH-2.0-OpenSSH_9.6p1 Ubuntu-3ubuntu13.20
256 SHA256:hj3TiJ5FbOkr+tPDkGGVXFy4vsYXOS/9SoxUgvfc+JE 192.0.2.10 (ED25519)

## کاربر و کلید
Generating public/private ed25519 key pair.
Your identification has been saved in /home/ubuntu/lab-keys/client-key
Your public key has been saved in /home/ubuntu/lab-keys/client-key.pub
The key fingerprint is:
SHA256:nGU3OohevOS0Hs0TAZ09/UriXzzSvIYjv+yR7klo6jE ubuntu@qbc14-week2
The key's randomart image is:
+--[ED25519 256]--+
|        .. o .   |
|         .o o .  |
|          + o. . |
|       + = +... .|
|      . S +. ooo |
|     . = = oo.o+o|
|      . =E+o =o.o|
|       . .=o+o+o |
|        oo  =O+  |
+----[SHA256]-----+
## کانفیگ sshd
ListenAddress 192.0.2.10
Port 22
HostKey /run/qbc14-week02/sshd_key
PidFile /run/qbc14-week02/sshd.pid
AllowUsers qbcw2student
UsePAM yes
StrictModes yes
AuthorizedKeysFile .ssh/authorized_keys
# Add explicit password, keyboard-interactive, root and forwarding settings.

PubkeyAuthentication yes
AuthenticationMethods publickey
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
DisableForwarding yes
AllowTcpForwarding no
AllowAgentForwarding no
X11Forwarding no
AllowStreamLocalForwarding no
PermitTunnel no
## سیاست فایروال
Firewall is active and enabled on system startup
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
192.0.2.10 53/udp          ALLOW IN    192.0.2.0/26              
192.0.2.10 53/tcp          ALLOW IN    192.0.2.0/26              
192.0.2.10 22/tcp          ALLOW IN    192.0.2.20                
192.0.2.10 8080/tcp        ALLOW IN    192.0.2.20                

## برگشت در صورت قفل شدن

sudo ip netns exec qbcw2-client dig +short @192.0.2.10 queue.week2.test A >> access.txt 2>&1
cat access.txt
== SSH from 192.0.2.20
qbcw2student
== HTTP from 192.0.2.20
HTTP/1.0 200 OK
Server: BaseHTTP/0.6 Python/3.12.3
Date: Wed, 16 Dec 2026 15:06:38 GMT
Content-Type: application/json
Content-Length: 17

{"status": "ok"}

== SSH from 192.0.2.30
ssh: connect to host 192.0.2.10 port 22: Connection timed out
== HTTP from 192.0.2.30
curl: (28) Connection timed out after 3047 milliseconds

== DNS
192.0.2.10

