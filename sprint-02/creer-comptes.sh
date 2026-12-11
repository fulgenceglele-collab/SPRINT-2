#!/bin/bash

FICHIER_MDP="/root/mdp-initiaux.csv"
JOURNAL="/var/log/sonagri-comptes.log"
ROLES_VALIDES=("admin" "dev" "guest")
NB_CREES=0
NB_IGNORES=0
NB_ERREURS=0

log() {
    local message="[$(date '+%Y-%m-%d %H:%M:%S')] [$1] ${*:2}"
    printf '%s\n' "$message" | tee -a "$JOURNAL"
}

erreur_fatale() {
    printf '[FATAL] %s\n' "$*" >&2
    exit 1
}

main() {
    [[ "$EUID" -eq 0 ]] || erreur_fatale "Lance avec sudo."
    [[ "$#" -eq 1 && -r "$1" ]] || erreur_fatale "Usage : sudo $0 personnel-test.csv"
    command -v openssl >/dev/null 2>&1 || erreur_fatale "openssl est requis."

    touch "$JOURNAL" "$FICHIER_MDP" || erreur_fatale "Impossible de préparer les fichiers."
    chmod 600 "$FICHIER_MDP" || erreur_fatale "Impossible de protéger le fichier des mots de passe."
    log INFO "Début du traitement de $1"

    local ligne=0 nom prenom identifiant role service site extra role_valide role_attendu groupe mot_de_passe
    while IFS=';' read -r nom prenom identifiant role service site extra || [[ -n "$nom$prenom$identifiant$role$service$site$extra" ]]; do
        ligne=$((ligne + 1))
        site="${site%$'\r'}"

        if [[ -z "$nom$prenom$identifiant$role$service$site$extra" ]]; then
            log INFO "Ligne $ligne vide, ignorée"
            NB_IGNORES=$((NB_IGNORES + 1))
            continue
        fi
        if [[ "$ligne" -eq 1 && "$nom" == "nom" && "$prenom" == "prenom" ]]; then
            log INFO "En-tête CSV détecté"
            continue
        fi
        if [[ -z "$nom" || -z "$prenom" || -z "$identifiant" || -z "$role" || -z "$service" || -z "$site" || -n "$extra" ]]; then
            log ERREUR "Ligne $ligne mal formée : six champs requis"
            NB_ERREURS=$((NB_ERREURS + 1))
            continue
        fi

        role_valide=false
        for role_attendu in "${ROLES_VALIDES[@]}"; do
            [[ "$role" == "$role_attendu" ]] && role_valide=true
        done
        if [[ "$role_valide" != true ]]; then
            log ERREUR "Ligne $ligne : rôle non autorisé '$role'"
            NB_ERREURS=$((NB_ERREURS + 1))
            continue
        fi

        if getent passwd "$identifiant" >/dev/null 2>&1; then
            log INFO "Compte déjà présent, ignoré : $identifiant"
            NB_IGNORES=$((NB_IGNORES + 1))
            continue
        fi

        groupe="$role"
        if ! getent group "$groupe" >/dev/null 2>&1; then
            if groupadd "$groupe"; then
                log INFO "Groupe créé : $groupe"
            else
                log ERREUR "Échec de création du groupe $groupe"
                NB_ERREURS=$((NB_ERREURS + 1))
                continue
            fi
        else
            log INFO "Groupe déjà présent : $groupe"
        fi

        if ! useradd -m -s /bin/bash -g "$groupe" -G "$groupe,users" -c "$prenom $nom ($service, $site)" "$identifiant"; then
            log ERREUR "Échec de création du compte $identifiant"
            NB_ERREURS=$((NB_ERREURS + 1))
            continue
        fi

        mot_de_passe="$(openssl rand -hex 12)"
        if [[ -z "$mot_de_passe" ]] || ! printf '%s:%s\n' "$identifiant" "$mot_de_passe" | chpasswd; then
            log ERREUR "Échec de définition du mot de passe pour $identifiant"
            userdel -r "$identifiant" >/dev/null 2>&1
            NB_ERREURS=$((NB_ERREURS + 1))
            continue
        fi
        if ! chage -d 0 "$identifiant"; then
            log ERREUR "Échec d'expiration du mot de passe pour $identifiant"
            userdel -r "$identifiant" >/dev/null 2>&1
            NB_ERREURS=$((NB_ERREURS + 1))
            continue
        fi
        if ! printf '%s;%s\n' "$identifiant" "$mot_de_passe" >> "$FICHIER_MDP"; then
            log ERREUR "Échec d'enregistrement du mot de passe pour $identifiant"
            NB_ERREURS=$((NB_ERREURS + 1))
            continue
        fi
        chmod 600 "$FICHIER_MDP"
        log INFO "Compte créé : $identifiant (groupe $groupe)"
        NB_CREES=$((NB_CREES + 1))
    done < "$1"

    log INFO "Résumé final : créés=$NB_CREES / ignorés=$NB_IGNORES / erreurs=$NB_ERREURS"
    printf 'Résumé final : créés=%s / ignorés=%s / erreurs=%s\n' "$NB_CREES" "$NB_IGNORES" "$NB_ERREURS"
    [[ "$NB_ERREURS" -eq 0 ]]
}

main "$@"
