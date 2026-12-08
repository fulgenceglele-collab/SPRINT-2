# SPRINT-2

 J1 — Permissions et partages Sonagri

## Matrice appliquée et tests réalisés

Tests effectués le **7 décembre 2026** avec les comptes de laboratoire `test-admin`, `test-dev` et `test-guest`. Les trois comptes ont été ajoutés au groupe `users` pour tester l'accès en écriture au partage `public`, en plus de leur groupe de rôle. `OK` signifie autorisé ; `REFUSÉ` signifie accès bloqué comme attendu par la matrice.

| Dossier | Propriétaire:groupe | Mode | admin (r/w/x) | dev (r/w/x) | guest (r/w/x) | Testé le / résultat |
|---|---|---:|---|---|---|---|
| `/srv/sonagri/public` | `root:users` | `2775` | `OK/OK/OK` | `OK/OK/OK` | `OK/OK/OK` après ajout à `users` | 07/12/2026 — test-admin, test-dev, test-guest : lecture, écriture et entrée OK. Pour test-guest, écriture refusée avant l'ajout à `users`, puis OK après ; résultat final conforme. |
| `/srv/sonagri/dev` | `root:dev` | `2770` | `REFUSÉ/REFUSÉ/REFUSÉ` | `OK/OK/OK` | `REFUSÉ/REFUSÉ/REFUSÉ` | 07/12/2026 — les neuf vérifications r/w/x ont donné les résultats attendus. |
| `/srv/sonagri/admin` | `root:admin` | `2770` | `OK/OK/OK` | `REFUSÉ/REFUSÉ/REFUSÉ` | `REFUSÉ/REFUSÉ/REFUSÉ` | 07/12/2026 — les neuf vérifications r/w/x ont donné les résultats attendus. |
| `/srv/sonagri/direction` | `root:admin` | `2750` | `OK/REFUSÉ/OK` | `REFUSÉ/REFUSÉ/REFUSÉ` | `REFUSÉ/REFUSÉ/REFUSÉ` | 07/12/2026 — lecture/écriture/entrée testées pour les trois comptes ; résultats attendus. |

Les tests ont été faits avec `test -r`, `test -w` et `test -x` via `sudo -u`; ils vérifient les bits d'accès effectifs. La liste des dossiers est également lisible pour les comptes autorisés par le droit `r`.

## Sortie réelle de `ls -ld /srv/sonagri/*`

Copie transcrite de la capture fournie après configuration :

```text
drwxrws--- 2 root admin 4096 déc.  7 19:07 /srv/sonagri/admin
drwxrws--- 2 root dev   4096 déc.  7 19:07 /srv/sonagri/dev
drwxr-s--- 2 root admin 4096 déc.  7 19:07 /srv/sonagri/direction
drwxrwsr-x 2 root users 4096 déc.  7 19:07 /srv/sonagri/public
```

Le `s` dans le champ groupe (`drwxrws...` ou `drwxr-s...`) confirme le SGID sur chacun des quatre partages.

## Comptes et groupes

Groupes créés : `admin`, `dev`, `guest`. Comptes de test : `test-admin`, `test-dev`, `test-guest`, chacun rattaché à son groupe de rôle respectif. Les comptes de test ont aussi été ajoutés au groupe `users` pour représenter les utilisateurs autorisés à écrire dans `public`.

## Remarque sur les fichiers créés par les collègues

SGID fait hériter le groupe du répertoire aux nouveaux éléments ; il ne donne pas automatiquement le droit d'écriture de groupe sur un fichier. Le mode du fichier dépend aussi de l'application et de l'`umask`. Si les collègues doivent modifier les mêmes fichiers, vérifier que les fichiers sont créés avec l'écriture de groupe (par exemple `umask 0002`, ou ACL par défaut selon la politique retenue). Aucun test de modification croisée de fichier n'a été effectué dans cette session.

## Commande de preuve


![Exécution du script : 10 comptes créés, 0 erreur](preuve-j2-execution.png)

![ShellCheck : aucun avertissement](preuve-j2-shellcheck.png)
