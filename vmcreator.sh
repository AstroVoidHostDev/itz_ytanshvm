#!/bin/bash

# ================= COLORS =================
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
CYAN="\e[36m"
MAGENTA="\e[35m"
BOLD="\e[1m"
RESET="\e[0m"

# ================= HEADER =================
header() {
clear
echo -e "${BOLD}${CYAN}"
cat << "EOF"
echo "██╗████████╗███████╗     ██╗   ██╗████████╗ █████╗ ███╗   ██╗███████╗██╗  ██╗"
echo "██║╚══██╔══╝╚══███╔╝     ╚██╗ ██╔╝╚══██╔══╝██╔══██╗████╗  ██║██╔════╝██║  ██║"
echo "██║   ██║     ███╔╝       ╚████╔╝    ██║   ███████║██╔██╗ ██║███████╗███████║"
echo "██║   ██║    ███╔╝         ╚██╔╝     ██║   ██╔══██║██║╚██╗██║╚════██║██╔══██║"
echo "██║   ██║   ███████╗        ██║      ██║   ██║  ██║██║ ╚████║███████║██║  ██║"
echo "╚═╝   ╚═╝   ╚══════╝        ╚═╝      ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝"
EOF
echo -e "${RESET}"
echo -e "${BOLD}${YELLOW}🚀 ITZ_YTANSH ATERNOS 24X7 CREATOR!${RESET}"
echo -e "${MAGENTA}⚡ One-Click • Professional • PM2 Powered${RESET}"
echo
}

pause() {
read -p "Press ENTER to continue..."
}

animate() {
text="$1"
color="$2"
for ((i=0; i<${#text}; i++)); do
  echo -ne "${color}${text:$i:1}${RESET}"
  sleep 0.03
done
echo
}

# ================= INSTALL DEPS =================
install_deps() {
animate "Installing system dependencies..." "$YELLOW"
sudo apt update -y && sudo apt upgrade -y
sudo apt install -y python3 python3-pip curl git

curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

sudo npm install -g pm2
pip install --upgrade pip
pip install discord.py mcstatus websockets requests colorama
npm install discord.js mineflayer

animate "All dependencies installed successfully ✅" "$GREEN"
}

# ================= SETUP FILES =================
setup_files() {
mkdir -p itz_aternos_bot
cd itz_aternos_bot || exit

# ---- config.json ----
cat > config.json <<EOF
{
  "discord_token": "PASTE_TOKEN_HERE",
  "default_admin_id": 0,
  "guild_id": null,
  "presence": [
    "Watching Aternos 24/7",
    "Subscribe ITZ_YTANSH",
    "Free Aternos Online",
    "ITZ_YTANSH BOT"
  ],
  "mc_defaults": {
    "username": "ITZ_YTANSH",
    "version": "1.21.1"
  },
  "process_prefix": "ITZ_YTANSH"
}
EOF

animate "Files created successfully 📁" "$GREEN"
}

# ================= CONFIG INPUT =================
configure_bot() {
echo -e "${YELLOW}Paste Discord Bot Token:${RESET}"
read token

echo -e "${YELLOW}Paste Default Admin Discord ID:${RESET}"
read adminid

sed -i "s/PASTE_TOKEN_HERE/$token/" config.json
sed -i "s/\"default_admin_id\": 0/\"default_admin_id\": $adminid/" config.json

animate "Configuration saved ✅" "$GREEN"
}

# ================= START BOT =================
start_bot() {
read -p "Start Aternos Bot now? (yes/no) -> " ch
if [[ "$ch" != "yes" ]]; then
  animate "Process cancelled ❌" "$RED"
  exit
fi

animate "Starting bots with PM2..." "$CYAN"

pm2 start bot.py --name ITZ_YTANSH-DISCORD
pm2 start mc_bot.js --name ITZ_YTANSH-MC
pm2 save
pm2 startup

animate "BOT SUCCESSFULLY STARTED 🚀" "$GREEN"
pm2 list
}

# ================= MAIN =================
header
install_deps
setup_files
configure_bot
start_bot

echo
echo -e "${BOLD}${GREEN}🎉 DONE! ITZ_YTANSH ATERNOS 24X7 IS LIVE 🔥${RESET}"
echo -e "${CYAN}Use /monitor in Discord to keep Aternos online${RESET}"
