#!/bin/bash
set -euo pipefail

# =====================================================
# 🚀 ITZ_YTANSH — ADVANCED VM CREATOR & MANAGER
# =====================================================

# -----------------------------
# Header
# -----------------------------
display_header() {
    clear
    cat << "EOF"
================================================================================
 ██╗████████╗███████╗    ██╗   ██╗████████╗ █████╗ ███╗   ██╗███████╗██╗  ██╗
 ██║╚══██╔══╝╚══███╔╝    ╚██╗ ██╔╝╚══██╔══╝██╔══██╗████╗  ██║██╔════╝██║  ██║
 ██║   ██║     ███╔╝      ╚████╔╝    ██║   ███████║██╔██╗ ██║███████╗███████║
 ██║   ██║    ███╔╝        ╚██╔╝     ██║   ██╔══██║██║╚██╗██║╚════██║██╔══██║
 ██║   ██║   ███████╗       ██║      ██║   ██║  ██║██║ ╚████║███████║██║  ██║
 ╚═╝   ╚═╝   ╚══════╝       ╚═╝      ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝
--------------------------------------------------------------------------------
        🚀 ITZ_YTANSH • ADVANCED VM CREATOR & MANAGER
        ⚡ High Performance • Secure • Professional
================================================================================
EOF
    echo
}

# -----------------------------
# Status Printer
# -----------------------------
print_status() {
    local type=$1
    local msg=$2
    case $type in
        INFO)    echo -e "\033[1;34m[INFO]\033[0m $msg" ;;
        WARN)    echo -e "\033[1;33m[WARN]\033[0m $msg" ;;
        ERROR)   echo -e "\033[1;31m[ERROR]\033[0m $msg" ;;
        SUCCESS) echo -e "\033[1;32m[SUCCESS]\033[0m $msg" ;;
        INPUT)   echo -e "\033[1;36m[INPUT]\033[0m $msg" ;;
        *)       echo "$msg" ;;
    esac
}

# -----------------------------
# Advanced Animation Loader
# -----------------------------
advanced_loader() {
    local title="${1:-VM ENGINE STATUS}"
    local msg="${2:-Initializing virtual machine environment}"
    local spin=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')

    echo -e "\n\033[1;36m$title\033[0m"
    echo -e "\033[0;37m$msg\033[0m\n"

    for i in {1..100}; do
        printf "\r\033[1;32m[%3d%%]\033[0m Initializing VM Engine... %s" \
        "$i" "${spin[i % ${#spin[@]}]}"
        sleep 0.025
    done
    echo -e "\n\033[1;32m✅ VM Engine Ready\033[0m\n"
}

# -----------------------------
# Validation
# -----------------------------
validate_input() {
    local type=$1 value=$2
    case $type in
        number) [[ "$value" =~ ^[0-9]+$ ]] ;;
        size)   [[ "$value" =~ ^[0-9]+[GgMm]$ ]] ;;
        port)   [[ "$value" =~ ^[0-9]+$ ]] && (( value>=23 && value<=65535 )) ;;
        name)   [[ "$value" =~ ^[a-zA-Z0-9_-]+$ ]] ;;
        username) [[ "$value" =~ ^[a-z_][a-z0-9_-]*$ ]] ;;
        *) return 1 ;;
    esac
}

# -----------------------------
# Dependency Check
# -----------------------------
check_dependencies() {
    local deps=(qemu-system-x86_64 wget cloud-localds qemu-img)
    for d in "${deps[@]}"; do
        command -v "$d" &>/dev/null || {
            print_status ERROR "Missing dependency: $d"
            exit 1
        }
    done
}

cleanup() {
    rm -f user-data meta-data 2>/dev/null || true
}
trap cleanup EXIT

# -----------------------------
# VM Storage
# -----------------------------
VM_DIR="${VM_DIR:-$HOME/vms}"
mkdir -p "$VM_DIR"

# -----------------------------
# OS OPTIONS
# -----------------------------
declare -A OS_OPTIONS=(
["Ubuntu 22.04"]="ubuntu|jammy|https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img|ubuntu22|ubuntu|ubuntu"
["Ubuntu 24.04"]="ubuntu|noble|https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img|ubuntu24|ubuntu|ubuntu"
["Debian 12"]="debian|bookworm|https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2|debian12|debian|debian"
)

# -----------------------------
# VM LIST
# -----------------------------
get_vm_list() {
    find "$VM_DIR" -name "*.conf" -exec basename {} .conf \; 2>/dev/null | sort
}

# -----------------------------
# SAVE CONFIG
# -----------------------------
save_vm_config() {
cat > "$VM_DIR/$VM_NAME.conf" <<EOF
VM_NAME="$VM_NAME"
IMG_URL="$IMG_URL"
HOSTNAME="$HOSTNAME"
USERNAME="$USERNAME"
PASSWORD="$PASSWORD"
DISK_SIZE="$DISK_SIZE"
MEMORY="$MEMORY"
CPUS="$CPUS"
SSH_PORT="$SSH_PORT"
IMG_FILE="$IMG_FILE"
SEED_FILE="$SEED_FILE"
CREATED="$(date)"
EOF
print_status SUCCESS "VM configuration saved"
}

# -----------------------------
# CREATE VM
# -----------------------------
create_new_vm() {
    advanced_loader "🚀 VM CREATION" "Preparing new virtual machine"

    select os in "${!OS_OPTIONS[@]}"; do
        [[ -n "$os" ]] && break
    done

    IFS='|' read -r _ _ IMG_URL HOSTNAME USERNAME PASSWORD <<< "${OS_OPTIONS[$os]}"

    read -p "VM Name: " VM_NAME
    read -p "Disk Size (20G): " DISK_SIZE; DISK_SIZE=${DISK_SIZE:-20G}
    read -p "RAM MB (2048): " MEMORY; MEMORY=${MEMORY:-2048}
    read -p "CPUs (2): " CPUS; CPUS=${CPUS:-2}
    read -p "SSH Port (2222): " SSH_PORT; SSH_PORT=${SSH_PORT:-2222}

    IMG_FILE="$VM_DIR/$VM_NAME.img"
    SEED_FILE="$VM_DIR/$VM_NAME-seed.iso"

    wget -O "$IMG_FILE" "$IMG_URL"
    qemu-img resize "$IMG_FILE" "$DISK_SIZE"

    cat > user-data <<EOF
#cloud-config
hostname: $HOSTNAME
ssh_pwauth: true
users:
  - name: $USERNAME
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
    passwd: $(openssl passwd -6 "$PASSWORD")
EOF

    cat > meta-data <<EOF
instance-id: $VM_NAME
local-hostname: $HOSTNAME
EOF

    cloud-localds "$SEED_FILE" user-data meta-data
    save_vm_config
    print_status SUCCESS "VM $VM_NAME created successfully"
}

# -----------------------------
# START VM
# -----------------------------
start_vm() {
    source "$VM_DIR/$1.conf"
    advanced_loader "⚡ STARTING VM" "Booting $VM_NAME"

    qemu-system-x86_64 \
      -enable-kvm -m "$MEMORY" -smp "$CPUS" \
      -drive file="$IMG_FILE",format=qcow2 \
      -drive file="$SEED_FILE",format=raw \
      -netdev user,id=n0,hostfwd=tcp::$SSH_PORT-:22 \
      -device virtio-net-pci,netdev=n0 \
      -nographic
}

# -----------------------------
# MAIN MENU
# -----------------------------
main_menu() {
while true; do
display_header
echo "1) Create VM"
echo "2) Start VM"
echo "0) Exit"
read -p "> " c
case $c in
1) create_new_vm ;;
2)
  vms=($(get_vm_list))
  select v in "${vms[@]}"; do start_vm "$v"; break; done ;;
0) exit ;;
esac
read -p "Press Enter..."
done
}

check_dependencies
main_menu
