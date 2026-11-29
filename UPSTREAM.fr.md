# Suivre GNOME : mise à jour d'EDS, d'Evolution et d'evolution-ews

Note de référence pour intégrer les nouvelles versions de GNOME dans le monodépôt. À relire avant
chaque mise à jour amont. Version anglaise : [`UPSTREAM.md`](UPSTREAM.md).

> **Règle absolue : lecture seule depuis GNOME.** On ne fait que des `git fetch` depuis GNOME. Aucun
> `git push` vers GNOME, et rien vers GitHub sans demande explicite. Le script
> [`tools\sync-upstream.ps1`](tools/sync-upstream.ps1) neutralise l'envoi sur ses copies
> (`pushurl = no_push`).

## 1. Principe

Les sources GNOME sont copiées en dur dans le monodépôt (pas de sous-module) :

| Projet | Dossier | Dépôt GNOME |
|---|---|---|
| EDS | `evolution-data-server/` | `gitlab.gnome.org/GNOME/evolution-data-server` |
| Evolution | `evolution/` | `github.com/GNOME/evolution` |
| evolution-ews | `evolution-ews/` | `gitlab.gnome.org/GNOME/evolution-ews` |

Chaque dossier a un dépôt de suivi local `<dossier>\.git-upstream` (ignoré par Git) contenant l'historique
GNOME complet et une branche `windows-native` (le port Windows posé sur l'amont). Le code WinUI (`winui/`)
ne dépend que de l'API d'EDS et de Camel.

Le script travaille sur **des copies** du dépôt de suivi : l'original n'est jamais modifié, sauf avec
`-Promote`.

## 2. État de référence (à mettre à jour à chaque synchronisation)

| Projet | Commit GNOME intégré | Version | Date |
|---|---|---|---|
| evolution-data-server | `55d9d5a43` | 3.63.1 | 2026-11-28 |
| evolution | `9165406943` | 3.63.1 | 2026-11-28 |
| evolution-ews | `81cee464` | 3.63.1 | 2026-11-28 |

Le patch `tools\patches\evolution-data-server.patch` est établi sur EDS `55d9d5a43` (même valeur dans
`$EdsBase` de `tools\check-prereqs.ps1`).

Première synchronisation (2026-11-28, branche `test/upstream-sync`) : EDS +33 commits, Evolution +24,
EWS +7, **aucun conflit**, compilation, tests (`run-tests.bat`) et vérification manuelle OK.

## 3. Procédure

Depuis la racine du dépôt, dépôt propre, sur une branche dédiée (ex. `test/upstream-sync`).

1. **Essai à blanc** (récupère GNOME, fusionne dans des copies, ne touche pas au monodépôt) :
   ```powershell
   .\tools\sync-upstream.ps1                      # les trois projets, cible origin/master
   .\tools\sync-upstream.ps1 -Project evolution-ews -Ref 3.62.2   # un projet, un tag
   ```
   Le résumé donne, par projet, les commits à intégrer, le nombre de fichiers touchés et les éventuels
   conflits. Ordre : EDS, puis EWS (dépend d'EDS), puis Evolution.
2. **Choisir la cible.** `master` est une version de développement (3.63.x) ; les tags stables sont
   x.y.z avec y pair (ex. 3.62.2). Ne pas passer d'un master à un tag plus ancien (retour en arrière).
3. **Appliquer** au monodépôt (index + arbre de travail), puis commiter :
   ```powershell
   .\tools\sync-upstream.ps1 -SkipFetch -Apply
   git commit -m "chore(upstream): fusion de GNOME <ref> dans EDS, Evolution et EWS"
   ```
   En cas de conflit, le script s'arrête et indique la copie à corriger (`<WorkDir>\<projet>-wt`) :
   résoudre là, terminer la fusion, puis relancer avec `-SkipFetch -Apply`.
4. **Compiler et tester (voir § 4)**, vérification manuelle.
5. **Régénérer le patch EDS** (§ 5), mettre à jour § 2 de cette note, `WINDOWS-PORT.md` /
   `WINDOWS-PORT.fr.md` (hashes) et `CHANGELOG.md`.
6. **Promouvoir** le résultat dans le dépôt de suivi original, pour que la prochaine fusion parte de
   là (sans quoi Git refusionne l'ancienne base ; sans conflit, mais inutilement) :
   ```powershell
   .\tools\sync-upstream.ps1 -SkipFetch -Apply -Promote
   ```
   (sur un monodépôt déjà à jour, `-Apply` répond « DÉJÀ À JOUR » et `-Promote` avance `windows-native`).
7. Fusionner la branche de test dans la branche de version quand tu le décides. **Rien n'est poussé** sans
   demande explicite.

## 4. Compiler et tester sans casser l'environnement

`tools\build-eds.bat` fait un `cmake --install` dans le préfixe commun `gtk-build\gtk\x64\release` : il
**écraserait l'EDS utilisé** par l'application. Tester d'abord sur une **copie du préfixe** (≈ 480 Mo) :

```powershell
robocopy gtk-build\gtk\x64\release C:\evo-test\gtk-build\gtk\x64\release /E /MT:8
$env:GTK_BUILD='C:\evo-test\gtk-build'; $env:BUILD_DIR='C:\evo-test\build'
$env:BUILD_INTERMEDIATE='C:\evo-test\build\intermediate'
tools\build-eds.bat            # compile et installe dans la copie
tools\build-winui-core.bat
tools\build-winui-app.bat
tools\run-tests.bat            # 100 % requis
```

Les scripts respectent `GTK_BUILD`, `BUILD_DIR` et `BUILD_INTERMEDIATE` (voir `tools\env.bat`).
Lancer ensuite l'application de test avec les mêmes variables :

```powershell
$env:GTK_BUILD='C:\evo-test\gtk-build'; $env:BUILD_DIR='C:\evo-test\build'
.\tools\run-winui.bat
```

`EvolutionWin.exe` lancé directement (double-clic) **ne démarre pas, sans message d'erreur** : il lui faut
les DLL de GLib et d'EDS dans le `PATH`, que `run-winui.bat` fournit.

## 5. Régénérer le patch EDS

Le patch = différence entre le commit GNOME de base et le résultat (port Windows inclus). Avec les copies
du script (`<WorkDir>`, par défaut `%TEMP%\evo-upstream-sync`) :

```powershell
git --git-dir=$env:TEMP\evo-upstream-sync\evolution-data-server.git diff <commit GNOME> HEAD > tools\patches\evolution-data-server.patch
```

Mettre à jour `$EdsBase` dans `tools\check-prereqs.ps1` avec ce même commit. Contrôle : sur une extraction
propre du commit GNOME, `git apply --check --ignore-whitespace tools\patches\evolution-data-server.patch`.

## 6. Pièges rencontrés

- **Fins de ligne.** Le monodépôt est en `core.autocrlf=true` (copies de travail en CRLF), les dépôts amont en
  LF. Sans `core.autocrlf=input` dans la copie, on obtient des centaines de fichiers « modifiés » et de
  faux conflits. Le script le configure ; ne pas fusionner à la main dans l'arbre du monodépôt.
- **Dépôt de suivi en retard.** `windows-native` de `.git-upstream` ne contient pas les modifications
  Windows ajoutées au monodépôt après l'import (ex. OpenPGP, secret-store). Le script commit d'abord
  l'état réel du monodépôt (« Sync ») pour ne rien perdre ; d'où l'intérêt du `-Promote`.
- **Application au monodépôt.** `git apply --cached` puis `git checkout` des fichiers : ne pas
  utiliser `git apply --index` (les fins de ligne CRLF de l'arbre de travail font échouer le contexte).
- **Compilateur figé par CMake.** Chaque dossier `build\intermediate\<projet>` mémorise le compilateur dans
  son `CMakeCache.txt`. Un dossier configuré sous Visual Studio 2022 y reste, alors que `env.bat` choisit par
  défaut Visual Studio 2026 : une copie de test dans un dossier neuf compile donc avec une autre chaîne que
  le dépôt (DLL de tailles différentes, et le MSI embarque le runtime de la chaîne utilisée). Avant une
  mise à jour, vérifier `CMAKE_C_COMPILER` dans les caches ; pour changer de chaîne, supprimer `eds`, `ews`,
  `evo-core`, `winui-app-obj` (et `msi-*`) dans `build\intermediate`, puis tout reconstruire. Chaîne de
  référence depuis 1.3.9 : Visual Studio 2026 (MSVC 14.51).
- **Profil partagé.** L'application de test lit le même profil que l'installation habituelle
  (`%LOCALAPPDATA%\EvolutionWin`, sources et caches EDS, identifiants). Un nouvel EDS peut migrer ces
  données de façon irréversible : tester avec la boîte de test, ne supprimer aucun compte existant.

## 7. Points de contrôle propres à une mise à jour

À regarder dans l'historique amont avant de compiler :

- changements d'API dans `src/camel/` et `src/libedataserver/` utilisés par `winui/core/evo-core-*.c`
  (le contrôle ABI de `run-tests.bat` et `evo-core-test` aident à les repérer) ;
- OAuth2 (`e-oauth2-service-*.c`), TLS/certificats (`camel-certdb.c`), IMAP (`camel-imapx-*.c`), MIME ;
- fichiers que le port Windows a aussi modifiés : EDS `CMakeLists.txt`, `camel-enums.h`,
  `camel-mime-utils.c`, `camel-imapx-utils.c`, `e-secret-store.c`, `camel-gpg-context.c` ;
  Evolution `mail-vfolder.c`, modules CalDAV/CardDAV ;
- nouvelles dépendances minimales (GLib, libsoup, libical) à comparer avec la pile gvsbuild de `deps/` ;
- vérification manuelle : IMAP (lecture, envoi), OAuth2 (Google / Microsoft 365), compte EWS/M365,
  contacts et calendrier.
