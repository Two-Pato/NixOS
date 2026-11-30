# NixOS Configuration

## Installation

### 1. Clone the repo

```bash
git clone https://github.com/Two-Pato/NixOS.git
```

```bash
cd ~/NixOS
```

<br>

### 2. Find your SSD (optional if already in config)

Find the SSD and put its ID in disko.nix:<br>

```bash
ls -l /dev/disk/by-id/ | grep -v -- '-part'
```

<br>

### 3. Partition, format and mount

```bash
sudo nix --extra-experimental-features 'nix-command flakes' run \
  'github:nix-community/disko/latest' -- \
  --mode destroy,format,mount \
  --yes-wipe-all-disks \
  --flake ~/NixOS#<host>
```

Verify that everything is mounted under `/mnt`:<br>

```bash
findmnt -R /mnt
```

<br>

### 4. Generate the hardware configuration (optional if already in config)

Filesystems are handled by disko, so they are skipped here:<br>

```bash
sudo nixos-generate-config \
  --root /mnt \
  --no-filesystems
```

<br>

### 5. Create your password hash

Create a locked-down secrets directory:<br>

```bash
sudo mkdir -p /mnt/persistent/secrets
```

```bash
sudo chmod 700 /mnt/persistent/secrets
```

Generate a yescrypt hash and store it:<br>

```bash
nix-shell -p mkpasswd \
  --run 'mkpasswd -m yescrypt' \
  | sudo tee /mnt/persistent/secrets/password
```

```bash
sudo chmod 600 /mnt/persistent/secrets/password
```

<br>

### 6. Put the flake where it will live

```bash
sudo mkdir -p /mnt/persistent/home/laurent
```

```bash
sudo cp -a ~/NixOS /mnt/persistent/home/laurent/NixOS
```

```bash
sudo chown -R 1000:100 /mnt/persistent/home/laurent
```

<br>

### 7. Install

For miyo (uses the CUDA binary cache):

```bash
sudo nixos-install --flake ~/NixOS#miyo --no-root-passwd \
  --option extra-substituters https://cache.nixos-cuda.org \
  --option extra-trusted-public-keys cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=
```

For every other host:

```bash
sudo nixos-install --flake ~/NixOS#<host> --no-root-passwd
```

<br>

## Updating the system

Apply changes from the flake directory:<br>

```bash
cd ~/NixOS
sudo nixos-rebuild switch --flake .#<host>
```
