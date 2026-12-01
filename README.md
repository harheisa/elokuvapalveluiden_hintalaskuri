# Elokuvapalveluiden hintalaskuri

Linux-ympäristössä (Arch Linux) toimiva palvelukokonaisuus, joka auttaa käyttäjää hahmottamaan suoratoistopalveluiden pirstaloitumista ja kustannuksia. Havainnolistamista varten valittavana on vain kolme elokuvaa.
Nämä elokuvat ovat kuitenkin kolmesta eri palvelusta, jota kautta saa kuvan kuukausihintojen[1] summan noususta.

Sovellus laskee yhteen eri suoratoistopalveluiden kuukausihinnat, jos käyttäjä haluaa katsoa tietyn elokuvan tai tiettyjä elokuvia. Mikäli elokuvan voi vuokrata halvemmalla jostain muusta palvelusta, sovellus mainitsee tämän elokuvan lyhyen kuvauksen yhteydessä.

[1] Kuukausihinnat ovat keväältä 2026.
## Arkkitehtuuri ja teknologiat

Projekti on toteutettu mahdollisimman yksinkertaisena ja kevyenä kokonaisuutena KISS-periaatetta (*Keep It Simple, Stupid*) noudattaen:

* **Backend:** Python (Flask) & Gunicorn
* **Frontend:** HTML5, CSS3 (sisältää Dark Mode -tilan) & JavaScript (Fetch API)
* **Data:** JSON-pohjainen tietovarasto (`services.json`)
* **Palvelinohjelmistot:** Nginx (Reverse Proxy) & Systemd-taustapalvelu
* **Tietoturva:** nftables-palomuuri

### Projektin rakenne
* `install.sh` – Automaattinen asennus- ja konfigurointiskripti Arch Linuxille.
* `app.py` – Flask-pohjainen taustapalvelu, joka lukee JSON-datan ja tarjoilee sen REST-rajapinnan kautta.
* `services.json` – Sisältää elokuvien tiedot, kuvaukset sekä suoratoisto- ja vuokrahinnat.
* `index.html` – Käyttöliittymä, hinnanlaskentalogiikka ja tumman tilan kytkin.

---

## Asennus (alunperin toteutettu Arch Linuxissa)

Projekti sisältää valmiin asennusskriptin (`install.sh`), joka asentaa tarvittavat riippuvuudet, luo Python-virtuaaliympäristön, määrittää Systemd-taustapalvelun sekä konfiguroi Nginxin ja palomuurin.

1. **Kloonaa repositorio hakemistoon 'linux-projekti' skriptan toimivuutta varten:**
   ```bash
   git clone https://github.com/harheisa/elokuvapalveluiden_hintalaskuri/ ~/linux-projekti
   cd ~/linux-projekti
   ```

2. **Anna skriptille suoritusoikeudet ja käynnistä asennus:**
   ```bash
   chmod +x install.sh
   ./install.sh
   ```

> [!IMPORTANT]
> **Älä aja asennusskriptiä `sudo`-komennolla!** Skripti luo virtuaaliympäristön nykyisen käyttäjän kotihakemistoon (`$HOME`) ja pyytää `sudo`-salasanaa automaattisesti vain niissä vaiheissa, joissa järjestelmätiedostoja (kuten systemd-palvelua) muokataan.

### Manuaalinen asennus (vaihtoehtoinen)
Jos haluat asentaa ympäristön käsin ilman skriptiä, asenna peruspaketit ja luo eristetty Python-ympäristö:

```bash
# 1. Asenna järjestelmäpaketit
sudo pacman -Syu --needed python python-pip nginx nftables

# 2. Luo ja aktivoi virtuaaliympäristö
cd ~/linux-projekti
python -m venv venv
source venv/bin/activate

# 3. Asenna Python-riippuvuudet
pip install flask gunicorn
```

---
## Kuvakaappaus
<img width="639" height="349" alt="kuva" src="https://github.com/user-attachments/assets/85c180c1-3d1f-4f6c-8d34-bd5ba5365d5e" />

## Kehitysprosessi ja lähteet

Teknologioiden valinnassa painotettiin selkeyttä, keveyttä ja hyvää yhteensopivuutta Linux-ympäristön kanssa. Toteutuksessa hyödynnettiin virallisia dokumentaatioita sekä tekoälyä arkkitehtuurin ja koodin jäsentelyssä:

* [Flask Quickstart](https://palletsprojects.com)
* [Gunicorn Deployment Guide](https://gunicorn.org)
* [Nginx Reverse Proxy Guide](https://nginx.com)
* [Arch Linux Wiki – systemd & nftables](https://archlinux.org)
