#!/bin/bash

if [[ $# -ne 1 || ! -r "$1" ]]; then
    echo "Usage : $0 fichier.csv" >&2
    exit 1
fi
if ! command -v lastlog >/dev/null 2>&1; then
    echo "Erreur : commande lastlog introuvable." >&2
    exit 1
fi

declare -A csv_comptes=()
while IFS=';' read -r nom prenom identifiant role service site extra || [[ -n "$identifiant" ]]; do
    identifiant="${identifiant%$'\r'}"
    [[ "$identifiant" == "identifiant" ]] && continue
    [[ -z "$identifiant" ]] && continue
    csv_comptes["$identifiant"]=1
done < "$1"

humains=()
while IFS=: read -r login _ uid _ _ _ shell; do
    if [[ "$uid" =~ ^[0-9]+$ ]] && (( uid >= 1000 )) &&
       [[ "$shell" != */nologin && "$shell" != */false ]] &&
       [[ "$login" != "nobody" ]]; then
        humains+=("$login")
    fi
done < <(getent passwd)

echo "=== Audit des comptes ==="
echo "Comptes humains actifs (UID >= 1000) : ${#humains[@]}"

echo
echo "=== Présents sur le système mais absents du CSV ==="
fantomes=0
for login in "${humains[@]}"; do
    if [[ ! ${csv_comptes[$login]+_} ]]; then
        echo "$login"
        fantomes=$((fantomes + 1))
    fi
done
if (( fantomes == 0 )); then
    echo "Aucun"
fi

echo
echo "=== Comptes du CSV non créés ==="
manquants=0
for login in "${!csv_comptes[@]}"; do
    if ! getent passwd "$login" >/dev/null 2>&1; then
        echo "$login"
        manquants=$((manquants + 1))
    fi
done
if (( manquants == 0 )); then
    echo "Aucun"
fi

echo
echo "=== Dernière connexion des comptes humains actifs ==="
for login in "${humains[@]}"; do
    lastlog -u "$login" | tail -n 1
done

echo
echo "Résumé : comptes actifs=${#humains[@]} / absents du CSV=$fantomes / non créés=$manquants"
