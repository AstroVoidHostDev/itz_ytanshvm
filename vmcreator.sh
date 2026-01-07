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
echo -e "${BOLD}🚀 ITZ_YTANSH DOCKER VM CREATOR (NON-KVM)${RESET}"
echo
}

# ================= DOCKER CHECK =================
if ! command -v docker &>/dev/null; then
  echo -e "${YELLOW}🐳 Installing Docker...${RESET}"
  curl -fsSL https://get.docker.com | sh
  systemctl start docker
  systemctl enable docker
fi

# ================= FUNCTIONS =================
create_vm() {
  read -p "🆔 VM Name: " name
  read -p "📦 OS (ubuntu/debian/alpine): " os
  read -p "🧠 RAM (e.g. 512m / 1g): " ram
  read -p "⚙️ CPU (e.g. 0.5 / 1): " cpu
  read -p "🌐 Host Port (SSH-like): " port

  image="ubuntu:22.04"
  [[ "$os" == "debian" ]] && image="debian:12"
  [[ "$os" == "alpine" ]] && image="alpine:latest"

  echo -e "${YELLOW}🚧 Creating container...${RESET}"

  docker run -dit \
    --name "$name" \
    --memory="$ram" \
    --cpus="$cpu" \
    -p "$port:22" \
    "$image" \
    sh -c "apt update 2>/dev/null || true; apt install -y openssh-server sudo 2>/dev/null || true; mkdir /run/sshd; echo root:itzytansh | chpasswd; /usr/sbin/sshd -D"

  echo -e "${GREEN}✅ VM CREATED!${RESET}"
  echo -e "🔐 Login: ssh root@YOUR_IP -p $port"
  echo -e "🔑 Password: itzytansh"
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
}

console_vm() {
  read -p "🖥 VM Name: " name
  docker exec -it "$name" bash || docker exec -it "$name" sh
}

# ================= MENU =================
while true; do
  header
  echo "1️⃣ Create Docker VM"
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
    *) echo "❌ Invalid"; sleep 1 ;;
  esac
done
