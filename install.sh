#!/bin/bash

# Asennusskripti: Elokuvapalveluiden hintalaskuri

# Pysäytetään skripti virhetilanteessa
set -e

# Estetään skriptin ajaminen suoraan root-oikeuksilla (sudo)
if [ "$EUID" -eq 0 ]; then
  echo "Virhe: Älä aja asennusskriptiä sudo-komennolla!"
  echo "Jos koko skripti ajetaan sudo:lla, muuttuja \$HOME saattaa osoittaa pääkäyttäjän hakemistoon (/root) tavallisen käyttäjän kotikansion sijaan."
  echo "Aja skripti tavallisena käyttäjänä (esim. ./install.sh). Skripti kysyy salasanaa tarvittaessa."
  exit 1
fi

# Määritetään polut muuttujilla siisteyden vuoksi
PROJ_DIR="$HOME/linux-projekti"
VENV_DIR="$PROJ_DIR/venv"

echo "--- Käynnistetään järjestelmän automaattinen konfigurointi ---"

# 1. PAKETTIEN ASENNUS
# --needed varmistaa, ettei jo asennettuja paketteja ladata turhaan.
echo "[1/6] Asennetaan järjestelmäpaketit..."
sudo pacman -S --needed --noconfirm python python-pip nginx nftables

# 2. PYTHON-YMPÄRISTÖN PYSTYTYS
echo "[2/6] Luodaan Python-virtuaaliympäristö ja asennetaan riippuvuudet..."
python -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"
pip install flask gunicorn

# 3. OIKEUKSIEN HALLINTA
echo "[3/6] Säädetään tiedosto-oikeudet..."
# Myönnetään Nginxille (user: http) pääsy kotihakemiston läpi projektikansioon
chmod o+x "$HOME"
chmod -R 755 "$PROJ_DIR"
# Varmistetaan, että käyttäjä omistaa tiedostot (jos niitä on luotu sudolla)
sudo chown -R $USER:$USER "$PROJ_DIR"

# 4. SYSTEMD-PALVELUN LUONTI
# Kirjoitetaan .service-tiedosto suoraan järjestelmäkansioon käyttäen 'tee'-komentoa
echo "[4/6] Luodaan Systemd-taustapalvelu..."
sudo tee /etc/systemd/system/leffapalvelu.service > /dev/null <<EOF
[Unit]
Description=Leffahinta-laskuri Gunicorn-palvelu
After=network.target

[Service]
User=$USER
Group=http
WorkingDirectory=$PROJ_DIR
Environment="PATH=$VENV_DIR/bin"
ExecStart=$VENV_DIR/bin/gunicorn --workers 3 --bind 127.0.0.1:5000 app:app

[Install]
WantedBy=multi-user.target
EOF

# 5. NGINX-REVERSE PROXY KONFIGURAATIO
echo "[5/6] Kirjoitetaan Nginx-konfiguraatio..."
sudo tee /etc/nginx/nginx.conf > /dev/null <<EOF
worker_processes  1;
events {
    worker_connections  1024;
}
http {
    include       mime.types;
    default_type  application/octet-stream;
    sendfile        on;

    server {
        listen       80;
        server_name  localhost;

        location / {
            root   $PROJ_DIR/frontend;
            index  index.html;
            try_files \$uri \$uri/ =404;
        }

        location /api {
            proxy_pass http://127.0.0.1:5000;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
        }
    }
}
EOF

# 6. PALVELUIDEN KÄYNNISTYS JA AKTIVOINTI
echo "[6/6] Aktivoidaan ja käynnistetään Linux-palvelut..."
sudo systemctl daemon-reload
sudo systemctl enable --now leffapalvelu.service
sudo systemctl enable --now nginx
sudo systemctl enable --now nftables

echo "--- ASENNUS VALMIS! ---"
echo "Palvelu on nyt käytettävissä portissa 80."
