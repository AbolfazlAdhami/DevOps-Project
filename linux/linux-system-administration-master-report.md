# Linux System Administration Master Guide: User Management, File Permissions, and Link Architecture

This comprehensive master guide provides an end-to-end technical reference and operational playbook covering three foundational pillars of Linux system administration:
1. **User and Group Management**
2. **File System Permissions (`chmod`) and Ownership (`chown`)**
3. **Soft Links vs. Hard Links Architecture**

---

## Module 1: User and Group Administration Architecture

User management enforces multi-user access control, security isolation, and accountability.

### 1. Account Metadata & Storage Files

Linux stores identity metadata across critical system configuration files:

```text
/etc/passwd  --> User account metadata (Username, UID, Primary GID, Home Dir, Shell)
/etc/shadow  --> Secure root-only password hashes and password expiration policies
/etc/group   --> Group definitions, GIDs, and secondary group member lists
/etc/gshadow --> Secure root-only group passwords and group administration details
```

### 2. Numerical Identifiers (UIDs and GIDs)

- **UID 0**: `root` Superuser.
- **UIDs 1–999**: System service accounts (e.g., `nobody`, `sshd`, `systemd`).
- **UIDs 1000+**: Standard user accounts assigned sequentially.

### 3. Primary vs. Secondary Groups

- **Primary Group**: Assigned in `/etc/passwd`. Default owner group for newly created files.
- **Secondary Groups**: Assigned in `/etc/group`. Grants supplementary access permissions.

### 4. Practical User & Group Command Reference

```bash
# Create user with home directory, custom shell, and comment
sudo useradd -m -s /bin/bash -c "Piyush SysAdmin" piyush

# Set user password
sudo passwd piyush

# Append user to secondary groups safely (ALWAYS combine -a with -G)
sudo usermod -aG developers,sudo piyush

# Purge user account along with home directory and mail spool
sudo userdel -r piyush

# Manage groups
sudo groupadd -g 1020 dev_team
sudo groupmod -n devops dev_team
sudo groupdel devops

# Manage group membership directly
sudo gpasswd -a user1 devops
sudo gpasswd -d user1 devops
sudo gpasswd -M user1,user2,user3 devops
```

---

## Module 2: File System Permissions (`chmod`) and Ownership (`chown`)

Permissions govern access rights for User (`u`), Group (`g`), and Others (`o`).

### 1. Permission Matrix & Octal Calculation

| Permission Bit | Symbolic | Octal | Regular File Impact | Directory Impact |
| :--- | :---: | :---: | :--- | :--- |
| **Read** | `r` | `4` | View file contents. | List directory contents (`ls`). |
| **Write** | `w` | `2` | Modify file contents. | Create, delete, rename files in directory. |
| **Execute** | `x` | `1` | Run executable file. | Enter directory (`cd`) & inspect metadata. |

### 2. Standard Permission Modes

- **`chmod 755` (`rwxr-xr-x`)**: Executable scripts and public directories.
- **`chmod 644` (`rw-r--r--`)**: Standard document and configuration files.
- **`chmod 600` (`rw-------`)**: Sensitive private keys and shadow files.

### 3. Command Usage Workflows

```bash
# Symbolic mode permission edits
chmod u+x deploy.sh
chmod go-w application.log
chmod ug=rw,o=r config.env

# Absolute octal mode edits
chmod 755 build_script.sh
chmod 600 id_rsa

# Ownership changes
sudo chown zaira database.sqlite
sudo chown zaira:developers /srv/project
sudo chown -R nakul:devops /var/www/html

# Immutable protection attribute
sudo chattr +i /etc/resolv.conf
lsattr /etc/resolv.conf
```

---

## Module 3: Soft Links vs. Hard Links Architecture

Links provide pointers to filesystem resources without duplicating physical disk block storage.

### 1. Inode Architecture

- **Inodes**: Kernel structures holding file metadata (size, owner, permissions, block pointers), but **not** the filename.
- **Directories**: Lookup tables mapping file names to inode numbers.

### 2. Structural Comparison Matrix

| Feature | Hard Link | Soft Link (Symbolic Link) |
| :--- | :--- | :--- |
| **Inode Number** | Same inode as original file. | Distinct, new inode. |
| **Data Storage** | Direct mirror reference to data blocks. | Path text string pointing to target file. |
| **Cross-Filesystem** | Cannot cross filesystems/mounts. | Can cross different filesystems. |
| **Link Directories** | Cannot link to directories. | Can link to directories. |
| **Original File Deleted** | Data persists intact (until link count = 0). | Soft link breaks ("dangling link"). |
| **Creation Command** | `ln source hardlink` | `ln -s source softlink` |

### 3. Bash Link Commands & Inspection

```bash
# Create hard link
ln testdata.txt hardlink.txt

# Create soft link
ln -s testdata.txt softlink.txt

# Inspect inodes and target pointers
ls -li testdata.txt hardlink.txt softlink.txt

# Find all hard links associated with a specific file
find /path -xdev -samefile testdata.txt
```

---

## Comprehensive SysAdmin Best Practices Cheat Sheet

1. **Avoid Overwriting Groups**: Always use `usermod -aG` to append secondary groups. Omitting `-a` strips all previous secondary memberships.
2. **Directory Execution Rights**: Ensure directories possess execute permissions (`x`) whenever users need to navigate (`cd`) into them.
3. **Hard Links for File Backup Redundancy**: Hard links share inodes and retain data even if the original filename is removed.
4. **Soft Links for Mount Points & Folders**: Use soft links (`ln -s`) whenever linking across different disks/partitions or linking directory trees.
5. **Security Isolation**: Restrict sensitive file permissions to `600` (`rw-------`) and enforce group-based permission inheritance for shared directory trees.
