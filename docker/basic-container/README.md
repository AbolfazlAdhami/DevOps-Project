# Linux Container Fundamentals

Small, hands-on Python examples for exploring Linux process behavior and some of the primitives used to build isolated environments. The repository includes experiments with namespaces, `chroot`, OverlayFS, and cgroups, plus demonstrations of orphan and zombie processes.

> **Learning project only.** This repository is not a production container runtime and is not a replacement for Docker, Podman, or other container tools. Some examples can consume system resources or perform privileged system operations.

## Project graphic

![Linux Container Fundamentals — project graphic](linkedin-container-fundamentals.jpg)

<!-- Download the graphic as [JPEG](linkedin-container-fundamentals.jpg) or [SVG](linkedin-container-fundamentals.svg). -->

## Contents

| File | Description |
| --- | --- |
| [`first.py`](first.py) | Experimental Linux isolation example using `clone()`, Linux namespaces, OverlayFS mounts, `chroot`, and a cgroup memory limit. |
| [`cgroup-sim.py`](cgroup-sim.py) | Allocates memory continuously in 1 MiB increments to demonstrate memory growth. |
| [`orphan.py`](orphan.py) | Uses `fork()` to demonstrate a child process continuing after its parent exits. |
| [`zombie.py`](zombie.py) | Uses `fork()` to demonstrate a child that has exited but has not yet been reaped by its parent. |
| [`Vagrantfile`](Vagrantfile) | Defines an Ubuntu Jammy VM, configures VirtualBox resources and installs Python 3 during provisioning. |
| [`linkedin-container-fundamentals.svg`](linkedin-container-fundamentals.svg) / [`linkedin-container-fundamentals.jpg`](linkedin-container-fundamentals.jpg) | Original 1200×627 graphic in vector and JPEG formats. |

## Requirements

- Python 3 for the Python examples.
- Linux for `first.py` and the `fork()`-based process examples. These scripts use Linux/Unix-specific system calls and are not directly portable to Windows or macOS.
- Vagrant and VirtualBox to create the VM defined in `Vagrantfile`.

`first.py` specifically assumes cgroup v1 paths and fixed directories under `/home/vagrant`. Systems using cgroup v2 or different filesystem layouts may not work without adapting the script. It also uses operations such as `mount`, `chroot`, and namespace creation, which generally require suitable Linux capabilities or root privileges.

## Getting started

### Run the examples on Linux

Clone the repository and enter its directory:

```bash
git clone <repository-url>
cd basic-container
```

Run the examples individually:

```bash
python3 orphan.py
python3 zombie.py
```

The process examples intentionally wait so you can inspect process state with tools such as `ps`. The orphan example exits its parent after 10 seconds; its child exits after 30 seconds. The zombie example leaves the exited child unreaped while its parent sleeps for 30 seconds.

To observe memory growth:

```bash
python3 cgroup-sim.py
```

Press Enter when prompted to start allocating memory. Stop it with `Ctrl+C` before it consumes excessive resources.

`first.py` is an experimental, privileged Linux example. Review its hard-coded paths and system calls before attempting to run it; use a disposable Linux VM rather than a production machine.

### Start the Vagrant VM

With Vagrant and VirtualBox installed, run from the project directory:

```bash
vagrant up
vagrant ssh
```

The VM uses the `ubuntu/jammy64` box, 1 GiB of memory, and 2 CPUs. Provisioning updates and upgrades system packages, then installs `python3` and `python3-pip`.

Manage the VM with:

```bash
vagrant halt     # Stop the VM
vagrant destroy  # Delete the VM
```

**Vagrant configuration note:** The project directory is not synced into the guest because the synced folder is explicitly disabled. Copy project files into the VM or change that setting if you want to run them there. The Vagrantfile also forwards guest port 80 to host port 8080, but this repository does not configure a web server.

## Syntax check

Check Python syntax without running the examples:

```bash
python3 -m py_compile cgroup-sim.py first.py orphan.py zombie.py
```

This command may create a `__pycache__` directory.

## Safety and limitations

- `cgroup-sim.py` allocates memory indefinitely; it has no built-in limit.
- `first.py` performs low-level system operations and assumes specific paths and cgroup v1 behavior. System-call failures are not handled robustly.
- The process examples intentionally demonstrate transient process states and use `fork()`.
- Run these examples only in a controlled, disposable environment. Do not use them on production systems.

## License

No license is currently specified. Unless a license is added, the repository should not be assumed to grant permission for reuse or redistribution.
