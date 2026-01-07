#!/bin/bash
set -e

# ================= COLORS =================
BOLD="\e[1m"
CYAN="\e[36m"
GREEN="\e[32m"
RED="\e[31m"
YELLOW="\e[33m"
RESET="\e[0m"

# ================= HEADER =================
header() {
clear
echo -e "${BOLD}${CYAN}"
cat << "EOF"
██╗████████╗███████╗     ██╗   ██╗████████╗ █████╗ ███╗   ██╗███████╗██╗  ██╗
██║╚══██╔══╝╚══███╔╝     ╚██╗ ██╔╝╚══██╔══╝██╔══██╗████╗  ██║██╔════╝██║  ██║
██║   ██║     ███╔╝       ╚████╔╝    ██║   ███████║██╔██╗ ██║███████╗███████║
██║   ██║    ███╔╝         ╚██╔╝     ██║   ██╔══██║██║╚██╗██║╚════██║██╔══██║
╚═╝   ╚═╝   ╚══════╝        ╚═╝      ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝
EOF
echo -e "${RESET}"
echo -e "${BOLD}🚀 ITZ_YTANSH DOCKER VM CREATOR • PRO EDITION${RESET}"
echo
}

# ================= DOCKER INSTALL =================
if ! command -v docker &>/dev/null; then
  echo -e "${YELLOW}🐳 Installing Docker...${RESET}"
  curl -fsSL https://get.docker.com | sh
  systemctl enable docker
  systemctl start docker
fi

# ================= FUNCTIONS =================
create_vm() {
  echo -e "${CYAN}🛠 CREATE NEW VM${RESET}"

  read -p "🆔 VM Name: " name
  read -p "👤 Username: " user
  read -s -p "🔑 Password: " pass
  echo
  read -p "📦 OS (ubuntu/debian/alpine): " os
  read -p "🧠 RAM (512m / 1g): " ram
  read -p "⚙️ CPU (0.5 / 1): " cpu
  read -p "🌐 Host Port (SSH): " port

  image="ubuntu:22.04"
  [[ "$os" == "debian" ]] && image="debian:12"
  [[ "$os" == "alpine" ]] && image="alpine:latest"

  volume="vm_${name}_data"

  docker volume create "$volume" >/dev/null

  echo -e "${YELLOW}🚧 Creating VM...${RESET}"

  docker run -dit \
    --name "$name" \
    --hostname "$name" \
    --memory "$ram" \
    --cpus "$cpu" \
    --restart unless-stopped \
    -p "$port:22" \
    -v "$volume:/data" \
    "$image" \
    sh -c "
      apk add openssh sudo >/dev/null 2>&1 || \
      (apt update && apt install -y openssh-server sudo);
      useradd -m $user || true;
      echo '$user:$pass' | chpasswd;
      echo '$user ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers;
      mkdir -p /run/sshd;
      /usr/sbin/sshd -D
    "

  echo -e "${GREEN}✅ VM CREATED SUCCESSFULLY${RESET}"
  echo -e "🔗 SSH: ssh $user@YOUR_IP -p $port"
  echo -e "📁 Data Folder: /data (persistent)"
}

start_vm() {
  read -p "▶ VM Name: " name
  docker start "$name"
}

stop_vm() {
  read -p "⏹ VM Name: " name
  docker stop "$name"
}

delete_vm() {
  read -p "❌ VM Name: " name
  docker rm -f "$name"
  docker volume rm "vm_${name}_data" 2>/dev/null || true
  echo -e "${GREEN}🗑 VM Deleted${RESET}"
}

console_vm() {
  read -p "🖥 VM Name: " name
  docker exec -it "$name" bash || docker exec -it "$name" sh
}

# ================= MENU =================
while true; do
  header
  echo "1️⃣ Create VM"
  echo "2️⃣ Start VM"
  echo "3️⃣ Stop VM"
  echo "4️⃣ VM Console"
  echo "5️⃣ Delete VM"
  echo "6️⃣ List VMs"
  echo "0️⃣ Exit"
  echo
  read -p "👉 Choose: " c

  case $c in
    1) create_vm ;;
    2) start_vm ;;
    3) stop_vm ;;
    4) console_vm ;;
    5) delete_vm ;;
    6) docker ps -a ;;
    0) exit ;;
    *) echo -e "${RED}❌ Invalid option${RESET}"; sleep 1 ;;
  esac
done
