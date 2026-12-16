# گزارش دسترسی SSH و فایروال

## کاربر و کلید

    sudo useradd -m -s /bin/bash qbcw2student
    sudo usermod -p '*' qbcw2student
    ssh-keygen -t ed25519 -N '' -f ~/lab-keys/client-key
    sudo install -d -m 0700 -o qbcw2student -g qbcw2student /home/qbcw2student/.ssh
    sudo install -m 0600 -o qbcw2student -g qbcw2student ~/lab-keys/client-key.pub /home/qbcw2student/.ssh/authorized_keys

فینگرپرینت کلید سرور در `known_hosts` با خروجی `lab.sh setup b` یکسان بود:

    SHA256:j6xsPgPDCEw+kbkFkTuID9oK6fH3PoXjPz5Ol5bV1kI

## کانفیگ sshd

| تنظیم | دلیل |
| :-: | :-: |
| `PubkeyAuthentication yes` و `AuthenticationMethods publickey` | تنها روش ورود کلید عمومی است |
| `PasswordAuthentication no` | ورود با پسورد غیرفعال است |
| `KbdInteractiveAuthentication no` | ورود keyboard-interactive غیرفعال است |
| `PermitRootLogin no` | ورود root غیرفعال است |
| `DisableForwarding yes` | همهٔ انواع forwarding غیرفعال است |
| `AllowTcpForwarding no`، `AllowAgentForwarding no`، `X11Forwarding no`، `AllowStreamLocalForwarding no`، `PermitTunnel no` | غیرفعال بودن صریح فوروارد TCP، agent، X11، سوکت یونیکس و tunnel |

دستور `sshd -t` بدون خطا اجرا شد. دستور `id -un` در سشن SSH مقدار `qbcw2student` را چاپ کرد.

## سیاست فایروال

فایروال `active` و سیاست پیش‌فرض ورودی `deny` است.

| پورت | مبدأ مجاز |
| :-: | :-: |
| `53/udp` و `53/tcp` | `192.0.2.0/26` |
| `22/tcp` | `192.0.2.20` |
| `8080/tcp` | `192.0.2.20` |

| تست | نتیجه | دلیل |
| :-: | :-: | :-: |
| SSH از `192.0.2.20` | `qbcw2student` | رول پورت 22 و کلید معتبر |
| HTTP از `192.0.2.20` | `200 OK` | رول پورت 8080 |
| SSH از `192.0.2.30` | `Connection timed out` | رول مجاز ندارد و سیاست `deny` اعمال می‌شود |
| HTTP از `192.0.2.30` | `curl: (28)` | رول مجاز ندارد و سیاست `deny` اعمال می‌شود |
| DNS از شبکهٔ لب | `192.0.2.10` | پورت 53 برای `192.0.2.0/26` باز است |

## برگشت در صورت قفل شدن

از کنسول VM (با `multipass shell`) وارد می‌شویم، چون فایروال لب فقط داخل نیم‌اسپیس سرور است. سپس رول‌ها را بررسی و رول دسترسی را برمی‌گردانیم:

    sudo bash lab.sh firewall status numbered
    sudo bash lab.sh firewall allow from 192.0.2.20 to 192.0.2.10 port 22 proto tcp

اگر دسترسی برنگشت، فایروال لب موقتاً خاموش، رول اشتباه حذف و دوباره روشن می‌شود:

    sudo bash lab.sh firewall disable
    sudo bash lab.sh firewall delete NUMBER
    sudo bash lab.sh firewall enable
