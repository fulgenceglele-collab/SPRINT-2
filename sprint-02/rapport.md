# Rapport — Sprint 02

## J3 — Idempotence et robustesse
- Premier lancement : 10 comptes créés, 0 ignoré, 0 erreur.
- Deuxième et troisième lancements : 0 créé, 10 ignorés, 0 erreur.
- Test de robustesse : ligne vide ignorée; rôle `directeur` et champ manquant signalés; traitement poursuivi jusqu'au résumé.
- `/root/mdp-initiaux.csv` protégé en mode 600.
- `chage` confirme que le mot de passe doit être changé à la première connexion.

## J4 — Audit et sauvegarde
- Audit : 12 comptes humains actifs; `karim` et `s.tossou` présents sur le système mais absents du CSV; aucun compte du CSV manquant.
- Sauvegarde : archive créée dans `/srv/sauvegardes/2026-12-10/`.
- Cron : sauvegarde quotidienne planifiée à 02:00; exécution temporaire de test confirmée dans le journal.

## J5 — Réseau et validation
- Interface : `enp0s3`.
- Netplan validé sur yamllint.com, puis appliqué avec `netplan try` et `netplan apply`.
- Adresse fixe ajoutée : `192.168.10.20/24`; DHCP conservé pour l'accès NAT et DNS.
- Passerelle NAT : `10.0.2.2`.
- Pings de la passerelle, de `192.168.10.20` et de `google.com` : 2 réponses sur 2, 0 % de perte.

## À compléter avant le dépôt final
- Commande de validation finale exécutée le 11 décembre 2026; sortie conforme.
- Faire tester `creer-comptes.sh` par le binôme sur son CSV et joindre sa validation signée.
- Les groupes admin, dev et guest affichent leurs comptes; les 10 comptes CSV appartiennent aussi à users.
