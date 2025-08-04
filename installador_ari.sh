#!/bin/bash

sudo zypper install -y curl apache2 mariadb php8 php8-mysql apache2-mod_php8 net-tools-deprecated libnsl1 libgthread-2_0-0

# URL del instalador XAMPP Linux (ajusta si quieres otra versión)
URL="https://sourceforge.net/projects/xampp/files/XAMPP%20Linux/8.2.12/xampp-linux-x64-8.2.12-0-installer.run"
DEST_DIR="$HOME/apps/xampp"
INSTALLER="$DEST_DIR/xampp-installer.run"

# Crear directorio destino
mkdir -p "$DEST_DIR"

# Descargar el instalador con curl
echo "🔽 Descargando XAMPP con curl..."
curl -L "$URL" -o "$INSTALLER"

# Verificar que se descargó
if [[ ! -f "$INSTALLER" ]]; then
  echo "❌ Error: No se pudo descargar el instalador."
  exit 1
fi

# Dar permisos de ejecución
chmod +x "$INSTALLER"

# Ejecutar instalador con permisos sudo
echo "⚙️ Instalando XAMPP..."
sudo "$INSTALLER"

# Limpiar instalador
rm -f "$INSTALLER"

# Comprobar instalación
if [[ -d "/opt/lampp" ]]; then
  echo "✅ XAMPP instalado correctamente en /opt/lampp"
else
  echo "❌ Error: La instalación falló."
  exit 1
fi

ALIAS_NAME="xampp"
ALIAS_COMMAND="sudo /opt/lampp/lampp"

# Detectar shell y archivo de configuración
if [[ "$SHELL" == */bash ]]; then
    RC_FILE="$HOME/.bashrc"
elif [[ "$SHELL" == */zsh ]]; then
    RC_FILE="$HOME/.zshrc"
else
    echo "⚠️ Shell no reconocido. Por favor agrega manualmente el alias a tu archivo de configuración de shell."
fi

# Verificar si el alias ya existe
if grep -q "alias $ALIAS_NAME=" "$RC_FILE"; then
    echo "✔️ Alias '$ALIAS_NAME' ya está definido en $RC_FILE"
else
    echo "🔧 Agregando alias '$ALIAS_NAME' → $ALIAS_COMMAND a $RC_FILE"
    echo "alias $ALIAS_NAME=\"$ALIAS_COMMAND\"" >> "$RC_FILE"
    echo "✅ Alias agregado. Cargando configuración..."
    source "$RC_FILE"
fi

echo "Corrigiendo /etc/hosts para ProFTPD..."

LINE="127.0.0.1   localhost.localdomain localhost"

if ! grep -q "localhost.localdomain" /etc/hosts; then
    echo "Agregando línea necesaria al /etc/hosts..."
    echo "$LINE" | sudo tee -a /etc/hosts
    echo "Línea agregada."
else
    echo "✔️ /etc/hosts ya contiene la entrada necesaria."
fi

echo "✅ xammp instalado"

