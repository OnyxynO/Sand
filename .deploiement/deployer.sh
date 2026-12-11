#!/usr/bin/env bash
# Déploie vers le VPS avec un compte limité à ce site. Ne dépend d'aucune forge : rsync et ssh suffisent.
#   deployer.sh envoyer <source> <dossier de la fiche> [options rsync]
#   deployer.sh finir [partie]
# Modèle : _templates/deploiement-vps/ du workspace ouroboros. Ne pas modifier dans un dépôt.
set -euo pipefail

: "${DEPLOIEMENT_HOTE:?}" "${DEPLOIEMENT_COMPTE:?}" "${DEPLOIEMENT_CLE:?}" "${DEPLOIEMENT_EMPREINTE:?}"
echec() { echo "Échec : $1" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
( umask 077; printf '%s\n' "$DEPLOIEMENT_CLE" > "$TMP/cle"; printf '%s\n' "$DEPLOIEMENT_EMPREINTE" > "$TMP/empreinte" )
unset DEPLOIEMENT_CLE
CIBLE="$DEPLOIEMENT_COMPTE@$DEPLOIEMENT_HOTE"
SSH=(ssh -F /dev/null -i "$TMP/cle" -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes
  -o "UserKnownHostsFile=$TMP/empreinte" -o ConnectTimeout=20 -o ServerAliveInterval=30)

case "${1:-}" in
  envoyer)
    [ $# -ge 3 ] || echec "usage : envoyer <source> <dossier> [options rsync]"
    SOURCE="$2"; DOSSIER="$3"; shift 3
    if [ -d "$SOURCE" ]; then
      # Un build raté laisse un dossier vide : avec --delete, il effacerait le site.
      [ -n "$(ls -A "$SOURCE")" ] || echec "source vide : $SOURCE"
      SOURCE="${SOURCE%/}/"
    else
      [ -s "$SOURCE" ] || echec "source absente ou vide : $SOURCE"
    fi
    rsync "$@" -e "${SSH[*]}" -- "$SOURCE" "$CIBLE:$DOSSIER/"
    ;;
  finir)
    [ $# -le 2 ] || echec "usage : finir [partie]"
    "${SSH[@]}" "$CIBLE" finir ${2:+"$2"} </dev/null
    ;;
  *) echec "usage : envoyer | finir" ;;
esac
