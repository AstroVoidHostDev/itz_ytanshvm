#!/bin/bash
set -euo pipefail

# ==========================================================
# 👑 ITZ_YTANSH VM CREATOR — GOD LEVEL EDITION
# ==========================================================

VM_DIR="$HOME/itz_ytansh_vms"

# ---------------- COLORS ----------------
CYAN="\033[1;36m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
PURPLE="\033[1;35m"
BLUE="\033[1;34m"
RESET="\033[0m"

# ---------------- HEADER ----------------
display_header() {
    clear
    echo -e "$CYAN"
    cat << "EOF"
██╗████████╗███████╗     ██╗   ██╗████████╗ █████╗ ███╗   ██╗███████╗██╗  ██╗
██║╚══██╔══╝╚══███╔╝     ╚██╗ ██╔╝╚══██╔══╝██╔══██╗████╗  ██║██╔════╝██║  ██║
██║   ██║     ███╔╝       ╚████╔╝    ██║   ███████║██╔██╗ ██║███████╗███████║
██║   ██║    ███╔╝         ╚██╔╝     ██║   ██╔══██║██║╚██╗██║╚════██║██╔══██║
╚═╝   ╚═╝   ╚══════╝        ╚═╝      ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝
EOF
    echo -e "$RESET"
    echo -e "$GREEN🚀 ITZ_YTANSH • VM CREATOR • QEMU POWERED$RESET"
    echo -e "$YELLOW⚡ One Click • Pro • Secure • Fast$RESET"
    echo -e "$PURPLE👑 Created by ITZ_YTANSH$RESET"
    echo -e "$BLUE━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$RESET"
    echo
}

# ---------------- LOGS ----------------
log() { echo -e "$BLUE[INFO]$RESET $1"; }
ok() { echo -e "$GREEN[SUCCESS]$RESET $1"; }
warn() { echo -e "$YELLOW[WARN]$RESET $1"; }
err() { echo -e "$RED[ERROR]$RESET $1"; }

# ---------------- DEP CHECK ----------------
check_deps() {
    for d in qemu-system-x86_64 qemu-img cloud-localds wget; do
        command -v $d &>/dev/null || {
            err "Missing dependency: $d"
            echo "Install: sudo apt install qemu-system cloud-image-utils wget"
            exit 1
        }
    done
}

# ---------------- OS LIST ----------------
declare -A OS_LIST=(
["Ubuntu 22.04"]="https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
["Ubuntu 24.04"]="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
["Debian 12"]="https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2"
)

mkdir -p "$VM_DIR"

# ---------------- CREATE VM ----------------
create_vm() {
    display_header
    log "Create New VM"

    echo "Select OS:"
    i=1
    for os in "${!OS_LIST[@]}"; do
        echo " $i) $os"
        map[$i]="$os"
        ((i++))
    done

    read -p "Choice: " c
    OS_NAME="${map[$c]}"
    IMG_URL="${OS_LIST[$OS_NAME]}"

    read -p "VM Name: " VM
    read -p "Username: " USER
    read -s -p "Password: " PASS; echo
    read -p "RAM MB (2048): " RAM; RAM=${RAM:-2048}
    read -p "CPU (2): " CPU; CPU=${CPU:-2}
    read -p "Disk (20G): " DISK; DISK=${DISK:-20G}
    read -p "SSH Port (2222): " SSH; SSH=${SSH:-2222}

    IMG="$VM_DIR/$VM.qcow2"
    SEED="$VM_DIR/$VM-seed.iso"
    CONF="$VM_DIR/$VM.conf"

    log "Downloading OS image..."
    wget -q --show-progress "$IMG_URL" -O "$IMG"

    qemu-img resize "$IMG" "$DISK"

    cat > user-data <<EOF
#cloud-config
hostname: $VM
ssh_pwauth: true
users:
  - name: $USER
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
    passwd: $(openssl passwd -6 "$PASS")
EOF

    echo "instance-id: $VM" > meta-data
    cloud-localds "$SEED" user-data meta-data
    rm -f user-data meta-data

    cat > "$CONF" <<EOF
VM="$VM"
IMG="$IMG"
SEED="$SEED"
RAM="$RAM"
CPU="$CPU"
SSH="$SSH"
USER="$USER"
PASS="$PASS"
EOF

    ok "VM $VM Created Successfully"
    read -p "Press Enter..."
}

# ---------------- START VM ----------------
start_vm() {
    display_header
    select_vm || return
    source "$CONF"

    log "Starting $VM"
    log "SSH → ssh -p $SSH $USER@localhost"

    qemu-system-x86_64 \
      -enable-kvm \
      -m "$RAM" \
      -smp "$CPU" \
      -drive file="$IMG",if=virtio \
      -drive file="$SEED",format=raw \
      -netdev user,id=n1,hostfwd=tcp::$SSH-:22 \
      -device virtio-net-pci,netdev=n1 \
      -nographic
}

# ---------------- SELECT VM ----------------
select_vm() {
    files=("$VM_DIR"/*.conf)
    [[ ${#files[@]} -eq 0 ]] && { warn "No VMs found"; return 1; }

    echo "Available VMs:"
    i=1
    for f in "${files[@]}"; do
        echo " $i) $(basename "$f" .conf)"
        map[$i]="$f"
        ((i++))
    done

    read -p "Select VM: " c
    CONF="${map[$c]}"
}

# ---------------- DELETE VM ----------------
delete_vm() {
    display_header
    select_vm || return
    source "$CONF"

    read -p "Delete $VM ? (y/N): " yn
    [[ $yn == y ]] || return

    rm -f "$IMG" "$SEED" "$CONF"
    ok "VM Deleted"
    read -p "Press Enter..."
}

# ---------------- MENU ----------------
menu() {
    while true; do
        display_header
        echo "1) 🚀 Create VM"
        echo "2) ▶️  Start VM"
        echo "3) ❌ Delete VM"
        echo "0) 🚪 Exit"
        echo
        read -p "Choice: " ch

        case $ch in
            1) create_vm ;;
            2) start_vm ;;
            3) delete_vm ;;
            0) exit ;;
            *) warn "Invalid option" ;;
        esac
    done
}

# ---------------- RUN ----------------
check_deps
menu
