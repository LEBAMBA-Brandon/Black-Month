#!/usr/bin/env bash
# Prépare un VPS Debian/Ubuntu neuf pour recevoir le front Black Month Science.
# À lancer UNE fois, en root, sur le VPS. Relançable sans risque (idempotent).
#
#   bash setup_vps.sh --ssh-key-file blackmonth_deploy.pub [options]
#
# Options :
#   --ssh-key-file F   clé PUBLIQUE utilisée par GitHub Actions (obligatoire)
#   --env E            staging (défaut) ou production
#   --domain D         nom de domaine ; défaut : <ip-avec-tirets>.sslip.io,
#                      un domaine gratuit qui pointe déjà vers l'IP du VPS
#   --email M          email pour les alertes d'expiration Let's Encrypt
#   --api-upstream U   API FastAPI ; défaut : http://127.0.0.1:8000
#
# Ce que fait le script :
#   1. installe nginx, certbot, rsync et le pare-feu ufw ;
#   2. crée l'utilisateur « deploy » (sans mot de passe, connexion par clé
#      uniquement), seul autorisé à écrire dans le dossier du site ;
#   3. obtient un certificat HTTPS Let's Encrypt (renouvelé automatiquement) ;
#   4. installe la configuration Nginx (en-têtes COOP/COEP, CSP, cache) ;
#   5. ouvre uniquement SSH, HTTP et HTTPS dans le pare-feu ;
#   6. affiche les valeurs à copier dans GitHub.
#
# En lançant ce script, vous acceptez les conditions d'utilisation de
# Let's Encrypt : https://letsencrypt.org/repository/

set -euo pipefail

ENV_NAME="staging"
DOMAIN=""
EMAIL=""
SSH_KEY_FILE=""
API_UPSTREAM="http://127.0.0.1:8000"
DEPLOY_USER="deploy"

die() { echo "ERREUR : $*" >&2; exit 1; }
step() { printf '\n==> %s\n' "$*"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --env) ENV_NAME="${2:-}"; shift 2 ;;
    --domain) DOMAIN="${2:-}"; shift 2 ;;
    --email) EMAIL="${2:-}"; shift 2 ;;
    --ssh-key-file) SSH_KEY_FILE="${2:-}"; shift 2 ;;
    --api-upstream) API_UPSTREAM="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,27p' "$0"; exit 0 ;;
    *) die "option inconnue : $1 (voir --help)" ;;
  esac
done

[ "$(id -u)" -eq 0 ] || die "lancez ce script en root."
command -v apt-get >/dev/null || die "système non pris en charge (Debian ou Ubuntu attendu)."
[ -n "$SSH_KEY_FILE" ] || die "--ssh-key-file est obligatoire (clé publique de GitHub Actions)."
[ -f "$SSH_KEY_FILE" ] || die "fichier introuvable : $SSH_KEY_FILE"
grep -q '^ssh-' "$SSH_KEY_FILE" || die "$SSH_KEY_FILE n'est pas une clé publique SSH (elle doit commencer par « ssh- »). N'envoyez jamais la clé privée."

case "$ENV_NAME" in
  staging) DEPLOY_PATH="/var/www/blackmonth-staging" ;;
  production) DEPLOY_PATH="/var/www/blackmonth" ;;
  *) die "--env doit valoir staging ou production." ;;
esac

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE="$SCRIPT_DIR/../nginx/blackmonth.conf.template"
SNIPPET="$SCRIPT_DIR/../nginx/snippets/blackmonth-app-headers.conf"
[ -f "$TEMPLATE" ] || die "modèle Nginx introuvable : $TEMPLATE (copiez tout le dossier deploy/)."
[ -f "$SNIPPET" ] || die "snippet Nginx introuvable : $SNIPPET"

PUBLIC_IP="$(hostname -I | tr ' ' '\n' | grep -E '^[0-9]+(\.[0-9]+){3}$' | grep -vE '^(10|127|192\.168)\.' | head -n1 || true)"
[ -n "$PUBLIC_IP" ] || die "adresse IPv4 publique introuvable ; précisez --domain."
[ -n "$DOMAIN" ] || DOMAIN="$(echo "$PUBLIC_IP" | tr '.' '-').sslip.io"

# ---------------------------------------------------------------------------
step "1/6 Installation des paquets"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q nginx certbot rsync ufw curl

# ---------------------------------------------------------------------------
step "2/6 Utilisateur « $DEPLOY_USER » et dossier $DEPLOY_PATH"
if ! id "$DEPLOY_USER" >/dev/null 2>&1; then
  adduser --disabled-password --gecos "Deploiement GitHub Actions" "$DEPLOY_USER"
fi
install -d -m 700 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "/home/$DEPLOY_USER/.ssh"
AUTH_KEYS="/home/$DEPLOY_USER/.ssh/authorized_keys"
touch "$AUTH_KEYS"
KEY_LINE="$(tr -d '\r' < "$SSH_KEY_FILE" | head -n1)"
grep -qxF "$KEY_LINE" "$AUTH_KEYS" || echo "$KEY_LINE" >> "$AUTH_KEYS"
chown "$DEPLOY_USER:$DEPLOY_USER" "$AUTH_KEYS"
chmod 600 "$AUTH_KEYS"

install -d -m 755 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "$DEPLOY_PATH" "$DEPLOY_PATH/releases"
if [ ! -e "$DEPLOY_PATH/current" ]; then
  # Page d'attente jusqu'au premier déploiement par GitHub Actions.
  install -d -m 755 -o "$DEPLOY_USER" -g "$DEPLOY_USER" "$DEPLOY_PATH/releases/initial"
  cat > "$DEPLOY_PATH/releases/initial/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>Black Month Science</title></head>
<body><p>Serveur prêt. Le premier déploiement de l'application arrive bientôt.</p></body></html>
HTML
  chown -R "$DEPLOY_USER:$DEPLOY_USER" "$DEPLOY_PATH/releases/initial"
  ln -sfn "$DEPLOY_PATH/releases/initial" "$DEPLOY_PATH/current"
  chown -h "$DEPLOY_USER:$DEPLOY_USER" "$DEPLOY_PATH/current"
fi

# ---------------------------------------------------------------------------
step "3/6 Pare-feu : SSH, HTTP et HTTPS uniquement"
SSH_PORT="$(sshd -T 2>/dev/null | awk '/^port /{print $2; exit}')"
SSH_PORT="${SSH_PORT:-22}"
ufw allow "$SSH_PORT/tcp" >/dev/null   # d'abord SSH, pour ne jamais se bloquer
ufw allow 80/tcp >/dev/null
ufw allow 443/tcp >/dev/null
ufw --force enable >/dev/null
ufw status | sed 's/^/    /'

# ---------------------------------------------------------------------------
step "4/6 Certificat HTTPS pour $DOMAIN"
install -d -m 755 /var/www/certbot
install -m 644 "$SNIPPET" /etc/nginx/snippets/blackmonth-app-headers.conf
SITE="/etc/nginx/sites-available/blackmonth-$ENV_NAME.conf"
rm -f /etc/nginx/sites-enabled/default

if [ ! -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ]; then
  # Site HTTP minimal, le temps que Let's Encrypt vérifie le domaine.
  cat > "$SITE" <<NGINX
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN;
    location /.well-known/acme-challenge/ { root /var/www/certbot; }
    location / { return 503; }
}
NGINX
  ln -sfn "$SITE" "/etc/nginx/sites-enabled/blackmonth-$ENV_NAME.conf"
  nginx -t
  systemctl reload nginx

  if [ -n "$EMAIL" ]; then
    CONTACT=(--email "$EMAIL")
  else
    CONTACT=(--register-unsafely-without-email)
  fi
  certbot certonly --webroot -w /var/www/certbot -d "$DOMAIN" \
    --non-interactive --agree-tos "${CONTACT[@]}" \
    || die "certificat refusé pour $DOMAIN. Vérifiez que ce domaine pointe vers $PUBLIC_IP ; avec sslip.io, la limite hebdomadaire de Let's Encrypt est parfois atteinte : réessayez avec --domain $(echo "$PUBLIC_IP" | tr '.' '-').nip.io"
fi

install -d -m 755 /etc/letsencrypt/renewal-hooks/deploy
cat > /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh <<'HOOK'
#!/bin/sh
systemctl reload nginx
HOOK
chmod 755 /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh

# ---------------------------------------------------------------------------
step "5/6 Configuration Nginx"
esc() { printf '%s' "$1" | sed 's/[|&\\]/\\&/g'; }
sed -e "s|{{DOMAIN}}|$(esc "$DOMAIN")|g" \
    -e "s|{{ROOT}}|$(esc "$DEPLOY_PATH/current")|g" \
    -e "s|{{API_UPSTREAM}}|$(esc "$API_UPSTREAM")|g" \
    "$TEMPLATE" > "$SITE"

# « http2 on; » n'existe qu'à partir de Nginx 1.25.1 (Ubuntu 24.04 : 1.24).
NGINX_VERSION="$(nginx -v 2>&1 | sed -E 's|.*nginx/([0-9.]+).*|\1|')"
if [ "$(printf '%s\n1.25.1\n' "$NGINX_VERSION" | sort -V | head -n1)" != "1.25.1" ]; then
  sed -i -e '/^\s*http2 on;\s*$/d' -e 's|listen 443 ssl;|listen 443 ssl http2;|' \
    -e 's|listen \[::\]:443 ssl;|listen [::]:443 ssl http2;|' "$SITE"
fi

ln -sfn "$SITE" "/etc/nginx/sites-enabled/blackmonth-$ENV_NAME.conf"
nginx -t
systemctl reload nginx

# ---------------------------------------------------------------------------
step "6/6 Vérification"
if curl -fsS -o /dev/null "https://$DOMAIN/"; then
  echo "    https://$DOMAIN répond."
else
  echo "    ATTENTION : https://$DOMAIN ne répond pas encore depuis le serveur."
fi

KNOWN_HOSTS="$(for f in /etc/ssh/ssh_host_ed25519_key.pub /etc/ssh/ssh_host_ecdsa_key.pub /etc/ssh/ssh_host_rsa_key.pub; do
  [ -f "$f" ] && printf '%s %s\n' "$PUBLIC_IP" "$(cut -d' ' -f1,2 "$f")"
done)"
if [ "$SSH_PORT" != "22" ]; then
  KNOWN_HOSTS="$(printf '%s\n' "$KNOWN_HOSTS" | sed "s|^$PUBLIC_IP |[$PUBLIC_IP]:$SSH_PORT |")"
  echo "    NOTE : SSH écoute sur le port $SSH_PORT ; le workflow suppose le port 22."
fi

cat <<EOF

======================================================================
 Serveur prêt. Dans GitHub : Settings > Environments > « $ENV_NAME »
======================================================================

 Secrets (Environment secrets) :
   VPS_HOST         $PUBLIC_IP
   VPS_USER         $DEPLOY_USER
   VPS_SSH_KEY      contenu du fichier de clé PRIVÉE (sur votre PC)
   VPS_KNOWN_HOSTS  les lignes ci-dessous, telles quelles :

$KNOWN_HOSTS

 Variables (Environment variables) :
   DEPLOY_PATH      $DEPLOY_PATH
   PUBLIC_URL       https://$DOMAIN

EOF
