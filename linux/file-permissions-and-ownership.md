# Linux File Permissions and Ownership: Technical Reference and Command Guide

File access control is the cornerstone of Linux system security. Every file and directory on a Linux file system is governed by explicit permission rules and ownership settings that determine which users can read, modify, or execute files.

---

## 1. Linux Permission Model Architecture

Linux permissions are divided into three user classes and three operational modes. Understanding how permissions apply to regular files versus directories is essential for system administration.

### User Classes

1. **User / Owner (`u`)**: The individual account that owns the file.
2. **Group (`g`)**: The group account that owns the file. All users belonging to this group inherit group permissions.
3. **Others (`o`)**: All other accounts on the system that are neither the owner nor members of the owner group.
4. **All (`a`)**: Represents all three classes simultaneously (`u`, `g`, and `o`).

### Permission Modes: Files vs. Directories

| Permission Bit | Symbolic | Octal Value | Effect on Regular Files | Effect on Directories |
| :--- | :---: | :---: | :--- | :--- |
| **Read** | `r` | `4` | Open and read file contents. | List filenames inside directory (e.g., via `ls`). |
| **Write** | `w` | `2` | Edit, modify, append, or truncate file content. | Create, delete, or rename files within the directory. |
| **Execute** | `x` | `1` | Run an executable script or binary program. | Traverse directory (`cd`) and access file metadata. |

### Interpreting Long Listing Output (`ls -l`)

Executing `ls -l` displays detailed file metadata, including permissions and ownership:

```text
-rw-r--r--. 1 root root   50 May 16 01:16 testdata.txt
drwxr-xr-x. 2 root root 4096 May 16 01:20 project_dir
```

Field Breakdown:
- **1st Character**: File type indicator:
  - `-`: Regular file
  - `d`: Directory
  - `l`: Soft link (symbolic link)
- **Characters 2–4 (`rw-`)**: Owner/User permissions (`r`=read, `w`=write, `-`=no execute).
- **Characters 5–7 (`r--`)**: Group permissions (`r`=read, `-`=no write, `-`=no execute).
- **Characters 8–10 (`r--`)**: Others permissions (`r`=read, `-`=no write, `-`=no execute).

---

## 2. Modifying File Permissions with `chmod`

The `chmod` (change mode) command alters read, write, and execute permissions on files and directories. `chmod` operates in two primary modes: Symbolic Mode and Absolute (Octal) Mode.

### 2.1 Symbolic Mode

Symbolic mode uses letters to represent user classes (`u`, `g`, `o`, `a`) and operators (`+`, `-`, `=`) to alter specific permissions.

| Operator | Action Description |
| :---: | :--- |
| `+` | Adds specified permission to existing permissions. |
| `-` | Removes specified permission. |
| `=` | Explicitly sets permissions, overriding previous permissions. |

#### Symbolic Mode Examples:

```bash
# Add execute permission for file owner
chmod u+x deploy_script.sh

# Remove write permission from group and others
chmod go-w sensitive_document.txt

# Explicitly set read and write permissions for user and group, read-only for others
chmod ug=rw,o=r application.conf

# Grant execute permission to all user classes
chmod +x start_server.sh
```

### 2.2 Absolute (Octal) Mode

Absolute mode sets permissions using a 3-digit octal (base-8) number. Each digit is calculated by summing the octal values of desired permissions:
- Read (`r`) = `4`
- Write (`w`) = `2`
- Execute (`x`) = `1`
- No Permission (`-`) = `0`

#### Common Octal Permission Combinations:

| Octal Value | Binary / Symbolic | Permissions Calculation | Typical Use Case |
| :---: | :---: | :--- | :--- |
| `777` | `rwxrwxrwx` | `(4+2+1)(4+2+1)(4+2+1)` | Full access for everyone (Security Risk!). |
| `755` | `rwxr-xr-x` | `(4+2+1)(4+0+1)(4+0+1)` | Executable scripts, public directories. |
| `700` | `rwx------` | `(4+2+1)(0)(0)` | Private scripts/directories for owner only. |
| `644` | `rw-r--r--` | `(4+2+0)(4+0+0)(4+0+0)` | Standard document/configuration files. |
| `600` | `rw-------` | `(4+2+0)(0)(0)` | Sensitive files (e.g., SSH private keys, `/etc/shadow`). |
| `745` | `rwxr--r-x` | `(4+2+1)(4+0+0)(4+0+1)` | Owner rwx, group read-only, others r-x. |

#### Octal Mode Examples:

```bash
# Set standard permissions for a web configuration file (rw-r--r--)
chmod 644 web.config

# Grant full control to owner, read/execute to group and others (rwxr-xr-x)
chmod 755 build_pipeline.sh

# Set owner-only access for a secret key (rw-------)
chmod 600 id_rsa

# Recursively set directory permissions to 755
chmod -R 755 /var/www/html
```

---

## 3. Managing Ownership with `chown` and Special Attributes

### 3.1 Changing File and Directory Ownership with `chown`

The `chown` (change owner) command changes user ownership, group ownership, or both.

```bash
# Syntax: chown [OPTIONS] USER[:GROUP] FILE

# Change owner to user 'zaira'
sudo chown zaira database.conf

# Change both owner ('zaira') and group ('developers')
sudo chown zaira:developers application.log

# Change group ownership only (note leading colon)
sudo chown :developers Shared/

# Recursively change ownership for an entire directory tree
sudo chown -R nakul:dev_team /opt/project_data/
```

### 3.2 Advanced Attributes with `chattr`

Beyond standard `rwx` permissions, Linux ext4/xfs filesystems support special file attributes via `chattr`.

```bash
# Make a file immutable (+i) — prevents deletion, renaming, or modification even by root!
sudo chattr +i /etc/resolv.conf

# View special attributes using lsattr
lsattr /etc/resolv.conf

# Remove immutable attribute (-i)
sudo chattr -i /etc/resolv.conf
```

---

## 4. Practical Permission Administration Workflows

### Scenario: Setting Up a Secure Shared Directory for Developers

```bash
# 1. Create shared directory and group
sudo groupadd devops
sudo mkdir -p /srv/shared_project

# 2. Assign owner to root and group to 'devops'
sudo chown -R root:devops /srv/shared_project

# 3. Set permissions: Owner (rwx), Group (rwx), Others (none)
sudo chmod 770 /srv/shared_project

# 4. Verify directory permissions and group ownership
ls -ld /srv/shared_project
```

### Key Takeaways Summary
1. **Directory Execute Bit (`x`)**: Directory execution permission is mandatory for users to `cd` into a directory and access file properties.
2. **Octal Math Calculation**: Calculate permissions by summing `4` (read), `2` (write), and `1` (execute) for each triplet.
3. **Immutable Protection**: Use `chattr +i` for critical configuration files to prevent accidental deletion or unauthorized editing.
