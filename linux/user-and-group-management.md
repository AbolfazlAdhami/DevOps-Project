# Linux User and Group Management: Technical Reference and Administration Guide

User account and group administration is a foundational core responsibility for Linux systems administrators. Proper account configuration enforces strict system access control, enables precise permission assignment, and ensures auditability across multi-user environment operations.

---

## 1. Fundamentals of User Accounts and System Configuration Files

Every user in Linux authenticates using a user account. Linux tracks identity, privileges, and default environments through core configuration files located in the `/etc` directory.

### Core Configuration Files Breakdown

| File Path | Description | Access Permissions | Key Fields / Format |
| :--- | :--- | :--- | :--- |
| `/etc/passwd` | Account details, default shell, home directory | World-readable (`644`) | `username:x:UID:GID:comment:home_dir:shell` |
| `/etc/shadow` | Encrypted password hashes & expiration details | Root-only (`600` / `400`) | `username:password_hash:lastchange:min:max:warn:inact:expire` |
| `/etc/group` | Group metadata and supplementary membership | World-readable (`644`) | `groupname:password:GID:user_list` |
| `/etc/gshadow` | Secure group passwords and group admin details | Root-only (`600` / `400`) | `groupname:password:admins:members` |

As documented in Linux system administration technical standards, password hashes were historically stored in `/etc/passwd`. Because `/etc/passwd` must remain world-readable to allow system utilities to map User IDs to names, security standards moved password hashes into `/etc/shadow`, which is strictly readable only by the superuser (`root`). In `/etc/passwd`, the password placeholder field is now designated by an `x`.

### Understanding UIDs and GIDs

Linux assigns numerical identifiers to every user account (User ID or UID) and group (Group ID or GID). By default, Linux system conventions allocate IDs according to distinct ranges:
- **UID / GID 0**: Reserved exclusively for the `root` superuser account.
- **UID / GID 1–999**: Reserved for system accounts, daemons, background services, and special administrative roles.
- **UID / GID 1000+**: Automatically assigned in sequential order to standard regular user accounts and custom groups.

### Primary vs. Secondary (Supplementary) Groups

Linux categorizes group memberships into two distinct operational types:
1. **Primary Group**: Stored directly in the user's `/etc/passwd` entry. Every user belongs to exactly one primary group. When a user creates a new file or directory, the file automatically inherits this primary group as its default group owner.
2. **Secondary (Supplementary) Groups**: Listed in `/etc/group`. A user can belong to multiple secondary groups. Secondary groups allow administrators to grant access to shared projects, departmental directories, or special privileges (such as `sudo` access) without altering the user's primary identity.

---

## 2. User Account Lifecycle Administration

Managing user accounts involves account creation, password management, profile modification, and decommissioning. The primary commands for managing user accounts are `useradd`, `usermod`, `userdel`, and `passwd`.

### 2.1 Account Creation with `useradd`

The `useradd` command creates new user accounts and provisions default configuration settings.

```bash
# Create a user with home directory (-m), custom shell (-s), and descriptive comment (-c)
sudo useradd -m -s /bin/bash -c "Piyush Developer" piyush

# Create a user with a specific UID and primary group
sudo useradd -u 1050 -g developers -m -s /bin/bash nakul

# Verify the user creation in /etc/passwd
tail -n 5 /etc/passwd
```

Key options for `useradd`:
- `-m`: Automatically creates the user's home directory (e.g., `/home/username`).
- `-s /path/to/shell`: Specifies the default login shell (e.g., `/bin/bash` or `/sbin/nologin`).
- `-c "Comment"`: Sets user metadata, such as full name or department.
- `-g group_name`: Specifies the primary group (must exist prior to running).
- `-u UID`: Assigns a specific numerical User ID.

### 2.2 Password Management with `passwd`

After creating a user, the account remains disabled or locked until a password is set using `passwd`.

```bash
# Set or update password for user piyush
sudo passwd piyush

# Lock a user account (prevents login)
sudo passwd -l piyush

# Unlock a locked user account
sudo passwd -u piyush

# Force user to change password upon next login
sudo passwd -e piyush
```

### 2.3 Account Modification with `usermod`

The `usermod` utility modifies existing user accounts. 

> **Critical SysAdmin Warning**: When adding a user to secondary groups, you must **always combine `-a` (append) with `-G` (`-aG`)**. Running `usermod -G group_name username` without the `-a` option will **overwrite and remove** all existing secondary group memberships for that user, potentially revoking critical access privileges.

```bash
# Safely append user piyush to secondary groups 'developers' and 'sudo'
sudo usermod -aG developers,sudo piyush

# Change user home directory and move existing files (-m)
sudo usermod -d /home/piyush_new -m piyush

# Change default shell
sudo usermod -s /bin/zsh piyush

# Rename username from piyush to piyush_dev
sudo usermod -l piyush_dev piyush
```

### 2.4 Account Decommissioning with `userdel`

When a user leaves an organization or account access is no longer required, the account is removed with `userdel`.

```bash
# Delete user account, but leave home directory and files intact
sudo userdel piyush

# Fully purge user account, home directory, and mail spool (-r)
sudo userdel -r developer1
```

Using the `-r` flag ensures that `/home/username` and associated mail files are permanently purged from the system, preventing orphaned files.

---

## 3. Group Management Architecture and Member Assignment

Grouping users simplifies administrative security policies. Instead of granting permissions to users individually, permissions are assigned to groups, and users are placed in appropriate groups.

### 3.1 Group Creation, Modification, and Deletion

Group administration uses the intuitive trio: `groupadd`, `groupmod`, and `groupdel`.

```bash
# Create a new group
sudo groupadd developers

# Create a group with a specific Group ID (GID)
sudo groupadd -g 1010 demo1

# Modify group ID with groupmod
sudo groupmod -g 1011 demo1

# Rename a group (-n new_name old_name)
sudo groupmod -n dev_team demo1

# Permanently delete a group
sudo groupdel dev_team
```

When a group is deleted via `groupdel`, member user accounts are not removed from the system. Users simply lose secondary membership in that group and revert to their remaining groups.

### 3.2 Advanced Group Administration with `gpasswd`

While `usermod -aG` updates user profiles, the `gpasswd` utility manages group memberships directly from the group perspective.

```bash
# Set a group password (stored in /etc/gshadow)
sudo gpasswd developers

# Add a specific user to a group (-a)
sudo gpasswd -a user1 developers

# Remove a specific user from a group (-d)
sudo gpasswd -d user1 developers

# Set explicit bulk group membership, replacing current members (-M)
# Note: Do not place spaces between usernames in the comma-separated list
sudo gpasswd -M user1,user2,user3 developers
```

---

## 4. Inspection Utilities and SysAdmin Best Practices

### Verification Commands

```bash
# Inspect current user identity, UID, GID, and all group memberships
id piyush

# List all groups a specific user belongs to
groups piyush

# View recent entries in /etc/group
tail -n 5 /etc/group
```

### Essential Learning Points Summary
1. **Always Use `-aG` for Group Additions**: Omitting `-a` during `usermod -G` strips existing secondary groups.
2. **Understand /etc/shadow Security**: Password hashes reside in `/etc/shadow` with restricted `600`/`400` root permissions to prevent offline brute-force cracking.
3. **Purge User Data on Offboarding**: Use `userdel -r` during account decommissioning to avoid leaving unowned orphaned files.
4. **Group-Based Access Scalability**: Manage permissions via groups rather than per-user assignments to maintain clean security control.
