# Journal des modifications

Toutes les évolutions notables d'EvolutionWin (portage natif Windows 11
d'Evolution) sont décrites ici, par version. La version en cours est dans
le fichier [`VERSION`](VERSION) ; c'est aussi celle de l'installeur
(`tools\build-msi.bat`). Le détail technique de chaque étape est dans
[`WINDOWS-PORT.md`](WINDOWS-PORT.md), les tâches restantes dans
[`TODO.md`](TODO.md).

Format : [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/),
numérotation [SemVer](https://semver.org/lang/fr/).

## [1.3.11] — en cours

### Modifié

- _(à venir)_

## [1.3.10] — 2026-11-29

### Modifié

- **Validation de la mise à jour GNOME (1.3.9) sur un compte réel** : la messagerie IMAP, un compte professionnel Microsoft 365 (OAuth2, EWS) et un compte Google (OAuth2, avec réception dans le programme d'un message envoyé depuis le compte M365) fonctionnent avec les sources EDS / Evolution / EWS fusionnées de GNOME `master` 3.63.1, sur le build Visual Studio 2026 de l'environnement de développement. Le PKCE de Yahoo, également modifié par GNOME, n'a pas pu être testé (pas de compte Yahoo).
- **Outillage — chaîne de compilation Visual Studio 2026** : l'environnement de développement (EDS, EWS, `evo-core`, application) est reconstruit avec Visual Studio 2026 (MSVC 14.51), comme le MSI 1.3.9 ; il restait configuré sous Visual Studio 2022 (CMake mémorise le compilateur par dossier de build). La note [`UPSTREAM.md`](UPSTREAM.md) / [`UPSTREAM.fr.md`](UPSTREAM.fr.md) décrit ce piège et la marche à suivre pour changer de chaîne.

## [1.3.9] — 2026-11-29

### Modifié

- **Sources GNOME — mise à jour vers `master` 3.63.1** : evolution-data-server (+33 commits, `55d9d5a43`), Evolution (+24, `9165406943`) et evolution-ews (+7, `81cee464`) sont fusionnés sans conflit avec le port Windows. Au programme : correctifs de sécurité et de stabilité (use-after-free et verrous dans CamelCertDB / CamelFolder / NNTP, épuisement de pile dans l'analyse IMAP et enriched), PKCE et durcissement OAuth2 (Google, Outlook, Yahoo), flag maildir « P », CRLF dans les parties MIME, option de threading à plat, option WebDAV sans sync-collection. Compilation d'EDS, `evo-core.dll`, application et `run-tests.bat` validés sur une copie du préfixe `gtk-build` ; le patch `tools\patches\evolution-data-server.patch` est régénéré sur la base `55d9d5a43`.
- **Outillage — suivi de GNOME** : nouveau script `tools\sync-upstream.ps1` (récupération en lecture seule depuis GNOME, fusion dans des copies, application au monodépôt, promotion du dépôt de suivi) et note de référence [`UPSTREAM.md`](UPSTREAM.md) / [`UPSTREAM.fr.md`](UPSTREAM.fr.md) (procédure, état de référence, pièges). `tools\check-prereqs.ps1` clone désormais EDS à la base du patch.

- **Notifications — regroupement des nouveaux messages** : les arrivées sont accumulées sur une fenêtre de 1,5 s. Jusqu'à 3 messages, les toasts restent individuels (expéditeur, objet, actions rapides) ; au-delà, un seul toast « X nouveaux messages à lire » (un seul signal sonore) remplace la rafale de toasts, par exemple à l'ouverture du programme. Un clic sur ce toast ouvre la messagerie.

## [1.3.8] — 2026-11-27

### Modifié

- **Messagerie — bandeau d'invitation plus compact (façon Outlook)** : le titre ne répète plus l'objet du message et porte l'état (« Acceptée le… ») sur sa ligne ; quand / lieu / organisateur / participants tiennent sur une seule ligne ; les boutons de réponse et la case « Envoyer une réponse » sont dans le coin supérieur droit du bandeau ; la mini-grille de la journée occupe toute la largeur (30 px par heure) sur un fond clair neutre, la réunion proposée reste en couleur d'accentuation et les autres événements sont colorés (ambre = occupé, bleu = libre). Le bandeau est désormais un cadre maison (icône + teinte par état) et non plus un InfoBar.
- **Contacts — fiche détaillée instantanée** : le menu contextuel (Copier, Coller, Catégoriser) était construit pour chaque ligne de la liste, avec une bascule par catégorie et par contact, ce qui figeait l'interface et rendait l'affichage de la fiche très long. Il n'est plus construit qu'au premier clic droit sur la ligne. Les notes du contact s'affichent aussi (la clé « notes » du moteur n'était pas lue).
- **Contacts — traces de diagnostic** : le chargement de la liste, son affichage (nombre de lignes, durée, réinitialisation de la sélection) et l'affichage de chaque fiche (durée, JSON illisible, exception) sont tracés dans `%LOCALAPPDATA%\EvolutionWin\errors.log` (lignes `[contacts]`). Une exception dans l'affichage de la fiche est désormais interceptée et journalisée.
- **Contacts — sélection fiable d'une ligne** : les traces ont montré que certains clics ne produisaient aucun changement de sélection (aucun événement). Les lignes étant glissables (export .vcf), un léger mouvement de la souris pendant le clic démarrait un glisser au lieu de sélectionner. Un clic simple force désormais la sélection de la ligne, et un glisser démarré sur une ligne non sélectionnée la sélectionne.
- **Thème clair / sombre des boîtes de dialogue** : toutes les boîtes de dialogue (création de compte, etc.) suivent maintenant le thème choisi dans Paramètres › Affichage au lieu de celui de Windows.

## [1.3.7] — 2026-11-23

### Catégories : la couleur d'Outlook l'emporte

- À la reprise des catégories d'un compte Microsoft 365 / Exchange Online, la couleur du compte remplace désormais la couleur locale d'une catégorie du même nom (auparavant la couleur locale était conservée, d'où des couleurs différentes de celles d'Outlook en ligne). Les modifications faites dans l'application continuent de remonter vers le compte. Gmail, qui ne fournit pas de couleur, n'est pas concerné.

### Calendrier : onglets de calendriers et mise à côté individuelle

- Les calendriers cochés s'affichent maintenant sous forme d'onglets colorés au-dessus de la grille, comme Outlook, y compris en vue groupée (superposée) : un onglet par calendrier, avec son nom, une croix qui le décoche et une flèche **→** qui le met dans son propre panneau à côté du groupe. Dans un panneau à côté, la flèche **←** le replace dans le groupe. On peut ainsi garder des calendriers regroupés et un ou plusieurs autres à côté (quatre panneaux à côté au plus). Les calendriers mis à côté sont mémorisés (`calendar.detached`). Le bouton « Côte à côte » du ruban continue de tout séparer d'un coup ; « superposés » regroupe tout. La flèche → n'apparaît que si le groupe compte au moins deux calendriers. Un clic sur l'onglet d'un calendrier du groupe met ses événements en avant (bordure épaisse, fond plus marqué, au premier plan) et estompe ceux des autres calendriers du groupe ; un nouveau clic sur le même onglet retire la mise en avant (vues semaine et jour). Un nouvel événement créé dans le panneau groupé va au calendrier actif, dans un panneau à côté à son calendrier.

### Volets de calendriers et de carnets : case du compte sans gel

- **Correctif** : la case d'un compte (ou d'un groupe) du volet Calendriers cochait TOUS ses calendriers dès qu'elle était dans l'état partiel (quelques calendriers cochés), ce qui lançait la lecture de dizaines de calendriers d'entreprise et figeait l'application. Désormais, dès qu'au moins un calendrier est affiché, un clic sur la case les décoche tous ; elle ne coche tout que depuis l'état vide, avec un avertissement (« Le chargement peut être très long… », Tout afficher / Annuler) quand le groupe compte plus de 5 éléments. Annuler remet la case dans son état. Même comportement pour les carnets d'adresses (`MainWindow.Sources.cpp`, `BuildSourcesPanel`).
- **Plafond de 10 calendriers affichés en même temps** : cocher un calendrier (ou la case d'un compte / groupe) qui ferait dépasser 10 est refusé, avec un avertissement (« Trop de calendriers affichés… ») ; la case retrouve son état. Les carnets d'adresses ne sont pas plafonnés. Les calendriers déjà affichés au-delà de 10 le restent jusqu'à ce qu'on en décoche.

### Toasts de nouveau message : compte de réception

- Le toast Windows affiche désormais le compte d'arrivée (« Compte : … », texte d'attribution en bas du toast) en plus de l'expéditeur et de l'objet. Le mode « Notifications confidentielles » le masque comme le reste (rappel : tant qu'il est actif, le toast se limite à « Ouvrez Evolution pour le lire »).

### Périodicité des événements : sélection, date de fin, indicateurs

- **Correctif** : dans l'éditeur d'événement, le panneau « Périodicité » ne permettait pas de choisir à la souris autre chose que « Aucune »/« Jamais » (les `ComboBox` ouvertes dans le `Flyout` du ruban ne recevaient pas les clics), donc le nombre d'occurrences restait sans effet. Les listes déroulantes sont remplacées par des `RadioButtons` sans popup.
- **Date de fin** : nouvelle option « À une date de fin » (`CalendarView` en ligne, règle `UNTIL`), en plus de « Jamais » et « Après un nombre d'occurrences ». Le moteur (`evo-core-calendar.c`) convertit la date en UTC d'après l'heure de début (RFC 5545) ; `DTSTART` est désormais posé avant la règle. Les règles `UNTIL` existantes sont relues et ne sont plus signalées comme personnalisées.
- **Indicateurs visuels** : les événements périodiques (double flèche) et privés (cadenas) affichent une icône dans leur bloc, à la manière d'Outlook (vues jour/semaine, bandeau « journée entière » et vue mois).

### Modifié

- _(à venir)_

## [1.3.6] — 2026-11-22

### Modifié

- **Correctif : mise à jour automatique, fermeture complète des processus d'Evolution.** Le script de fermeture de l'installeur ne visait pas `camel-index-control-1.2.exe` (nom exact différent) et ne couvrait que les processus WebView2 du dossier de données utilisateur. Il arrête maintenant tout processus lancé depuis le dossier d'installation (bin et libexec) et les processus WebView2 de l'ancien profil créé à côté de l'exécutable.
- **Correctif : erreur Edge « Création du répertoire de données impossible » au démarrage.** Le profil WebView2 (volet de lecture, signature) était créé à côté de l'exécutable, dans « C:\Program Files », non inscriptible ; le dossier `%LOCALAPPDATA%\EvolutionWin\WebView2` n'était fixé qu'à l'ouverture d'une fenêtre de rédaction. Il est maintenant fixé dès le lancement de l'application.

## [1.3.5] — 2026-11-21

### Modifié

- **Tests : campagne UI automatisée en lecture seule** (`tests/ui/test_ui_smoke.ps1`, UI Automation, lancée manuellement) : navigation et catégories de Paramètres, sans souris ni clavier simulés, avec liste blanche et liste noire ; rien n'est envoyé, supprimé ni modifié.

- **Notifications : toasts Windows pour le courrier et les rappels, bouton interne réservé au technique.**
  Les nouveaux messages et les rappels d'événements n'apparaissent plus dans le bouton « Notifications » de la
  barre d'état : ils sont signalés uniquement par les notifications système (toasts) de Windows. L'application
  s'enregistre désormais auprès du centre de notifications (`AppNotificationManager::Register()`, indispensable
  en mode non packagé : sans cela les toasts étaient envoyés mais jamais affichés) et un clic sur un toast
  ramène la fenêtre au premier plan sur le module Courrier ou Calendrier. Le bouton « Notifications » ne
  conserve plus que les notifications techniques : toute erreur affichée dans la barre d'état (connexion
  impossible, échec de synchronisation ou d'envoi…) y est historisée.

- **Nouveau message : compte affiché par défaut.** « Rédiger un nouveau mail » utilise désormais le compte du dossier affiché (et non plus le compte par
  défaut) ; le compte par défaut ne sert que si aucun compte n'est affiché (vue unifiée).

- **Intervalle de vérification du courrier réellement appliqué.** Le réglage « Vérification automatique du nouveau
  courrier » (Paramètres > Courrier > Réception : 1, 5, 15, 30 minutes ou manuellement uniquement) était affiché
  mais sans effet : le moteur relevait toujours toutes les 5 minutes. Nouvelle fonction `evo_core_set_refresh_interval`
  (evo-core) : le minuteur est recréé immédiatement au changement du réglage et au démarrage ; « Manuellement
  uniquement » désactive la relève automatique (F9 reste disponible). Défaut inchangé : 5 minutes.

- **Toast de nouveau message : expéditeur, objet et ouverture du bon mail.** Le toast affiche désormais le titre
  (« Nouveau message » ou « N nouveaux messages »), l'expéditeur puis l'objet du message le plus récent sur deux
  lignes (mode confidentiel inchangé). L'événement `new-mail` d'evo-core transmet l'identifiant (`uid`) du message ;
  un clic sur le toast ramène l'application au premier plan, ouvre le dossier concerné et sélectionne le message
  (affiché dans le volet de lecture).

- **Toasts de nouveau message : actions rapides et un toast par message.** Chaque toast propose les boutons
  « Supprimer » (vers la Corbeille), « Marquer » (message suivi) et « Fermer », traités sans afficher la fenêtre ;
  la liste du dossier affiché est rafraîchie ensuite et une erreur éventuelle apparaît dans le bouton
  « Notifications ». Quand plusieurs messages arrivent en même temps, le moteur émet un événement `new-mail` par
  message (expéditeur, objet et `uid` propres) : un toast chacun, jusqu'à 5 ; les suivants sont regroupés dans un
  dernier toast « N nouveaux messages ».

- **Toast de nouveau message : expéditeur et objet toujours renseignés.** À l'arrivée d'un message, le résumé n'est
  parfois pas encore disponible et l'événement `new-mail` partait avec l'expéditeur et l'objet vides, d'où un toast
  réduit à son titre. Ils sont maintenant lus dans le message avant l'affichage du toast.

- **Campagne de tests : notifications système.** Nouvelle suite `test_toast.cpp` (arguments des toasts, actions
  rapides, lignes du toast, intervalle de vérification du courrier) sur la logique extraite dans
  `ToastNotifications.h`, et test du contrat de l'événement `new-mail` (un événement par message, avec `uid`).

## [1.3.4] — 2026-11-20

### Corrigé

- **Fenêtre d'événement / invitation : début et fin restent cohérents.** Changer la date ou l'heure de début décale désormais la fin du même écart (14 h 30 – 15 h 30 passé à 16 h 30 donne 16 h 30 – 17 h 30), et une date ou une heure de fin antérieure au début est ramenée au début. Auparavant, la fin restait inchangée dans la fenêtre et n'était corrigée qu'à l'enregistrement.

### Modifié

- **Contacts : la fiche d'un contact indique son carnet d'adresses** (« compte › carnet », sous l'organisation), pour savoir où il se trouve quand plusieurs carnets sont affichés ensemble.
- **Contacts : copier / coller et glisser-déposer entre carnets d'adresses.** La liste des contacts accepte la sélection de plusieurs contacts (Ctrl / Maj). Le clic droit propose « Copier » (tous les contacts sélectionnés) et « Coller » (dans le carnet du contact cliqué) ; le clic droit sur un carnet d'adresses du volet de gauche propose « Coller » dans ce carnet ; Ctrl+C / Ctrl+V copient et collent dans le carnet actif. Chaque copie est une nouvelle fiche qui garde tous ses champs (photo, catégories…). Coller dans le carnet d'origine ouvre une fenêtre qui propose d'ajouter « (copier) » au nom des copies, de garder les mêmes noms, ou d'annuler. On peut aussi glisser un ou plusieurs contacts sur un carnet d'adresses du volet de gauche : copie, ou déplacement (l'original est supprimé une fois la copie réussie) en maintenant Maj. Nouvelle fonction du moteur : `evo_core_copy_contacts`.
- **Calendrier : affichage des calendriers côte à côte, comme Outlook.** Le bouton « Côte à côte » du ruban (Affichage) donne enfin un panneau par calendrier coché (quatre au plus, dans l'ordre du volet de gauche) dans les vues Jour / Semaine de travail / Semaine, au lieu de tout superposer. Chaque panneau a son titre (nom du calendrier, sur un bandeau de la couleur du calendrier) avec une croix qui décoche le calendrier, ses propres colonnes de jours, et ils partagent l'échelle des heures et le défilement vertical. Dans chaque panneau, la sélection de plage, le menu clic droit, le copier-coller, le déplacement et l'étirement fonctionnent ; un nouvel événement créé depuis un panneau va dans le calendrier de ce panneau (sauf calendrier de personne, en lecture seule). La vue Mois reste superposée, ainsi qu'avec un seul calendrier coché.
- **Calendrier : un événement se sélectionne, avec un contour d'accent visible.** Un clic (ou un clic droit) sur un événement des vues Jour / Semaine / Mois le sélectionne ; la plage sélectionnée est alors abandonnée, et inversement. Ctrl+C copie l'événement sélectionné et Ctrl+V le colle à l'endroit de la plage sélectionnée (sans effet dans une zone de saisie).
- **Calendrier : étirer une plage ou un événement par son bord haut ou bas.** Les bords de la plage sélectionnée se tirent (curseur vertical, pas de 15 minutes, durée minimale d'un quart d'heure). Un événement horaire sélectionné affiche des poignées en haut et en bas : le bloc suit la souris (il s'agrandit comme il se rétrécit, au-dessus de ses voisins), et au relâchement l'heure de début ou de fin est modifiée (même règles que le déplacement : pas d'événement périodique, en lecture seule ou sur la journée entière).
- **Calendrier : la plage sélectionnée reste affichée, et un clic droit ouvre un menu de création, comme Outlook.** Cliquer (créneau d'une demi-heure) ou glisser (au quart d'heure) sélectionne une plage de la grille Jour / Semaine sans ouvrir de fenêtre ; elle reste en place, même après une actualisation des agendas, jusqu'à ce qu'on en choisisse une autre. Le clic droit propose « Nouveau rendez-vous », « Nouvel événement d'une journée entière », « Nouvelle réunion Teams » (si un compte Microsoft 365 est configuré), « Coller » et « Aujourd'hui » ; le double clic sur la plage crée un rendez-vous. Un clic droit hors de la plage sélectionne d'abord le créneau cliqué.
- **Calendrier : copier / coller d'un événement.** Le clic droit sur un événement propose « Copier » ; « Coller », dans le menu d'une plage sélectionnée, crée un nouvel événement de même titre, durée et propriétés à l'heure de la plage (journée entière : au jour de la plage). Les participants ne sont pas recopiés, donc aucune invitation n'est envoyée.
- **Calendrier : déplacer un événement par glisser dans la grille.** On saisit un événement et on le dépose sur une autre heure ou un autre jour (Jour / Semaine) : un aperçu suit la souris au quart d'heure (y compris au-dessus d'autres événements) et l'événement garde sa durée ; son début se place sous le curseur, quel que soit l'endroit du bloc où on l'a saisi. Les événements périodiques, ceux d'un agenda en lecture seule et ceux de la journée entière ne se déplacent pas ainsi (un message l'explique). Le glisser vers l'extérieur (fichier .ics) reste possible.
- **Fenêtre d'événement : heures choisies dans une liste au quart d'heure, comme Gmail.** Les sélecteurs d'heure à boutons Valider / Annuler sont remplacés par une liste déroulante éditable (00:00 à 23:45 par pas de 15 minutes, sans validation) où l'on peut aussi taper n'importe quelle heure (« 14h07 », « 1407 », « 2pm »…) ; une saisie invalide revient à la dernière heure valide. Le décalage automatique de la fin reste actif.

## [1.3.3] — 2026-11-20

### Corrigé

- **Boîte de réception unifiée : la liste des messages ne clignote plus.** Chaque fin de relève en fond d'un compte reconstruisait entièrement la liste (vidage puis recréation de toutes les lignes), ce qui provoquait un clignotement toutes les secondes environ. La vue unifiée n'applique désormais que la différence, comme un dossier ordinaire : rien ne bouge si rien n'a changé, les indicateurs lu / suivi sont mis à jour en place, et la sélection et le défilement sont conservés.

### Modifié

- **Mise à jour automatique : installation sans interruption.** L'installeur est lancé en `/passive` (simple barre de progression, aucune question) avec l'élévation demandée explicitement (UAC) ; si elle est refusée, l'application reste ouverte. Avant la fermeture, Evolution attend (30 s au plus) que la Boîte d'envoi et le journal hors ligne soient vidés et que la synchronisation du dossier courant soit terminée. À la fin de l'installation, Evolution se relance tout seul (`LAUNCHAPP=1`).

- **Compteur de messages de la barre d'état fiable, avec le nombre de messages sélectionnés.** Il comptait la liste chargée, sans tenir compte de la recherche ni des filtres rapides (« Non lus »…), et ne disait rien du plafond de la liste. Il indique maintenant ce que le panneau affiche vraiment : « 12 messages affichés sur 500 chargés » quand un filtre ou une recherche masque des messages, « 500 messages chargés sur 3 214 dans le dossier » quand la liste est plafonnée alors que tout est en local, et « … — N sélectionnés » dès que plusieurs messages sont sélectionnés (les en-têtes de groupe de dates ne comptent pas). Il se met à jour à chaque changement de filtre, de recherche ou de sélection.

## [1.3.2] — 2026-11-19

### Modifié

- **Zoom du texte de lecture dans la barre d'état, comme Outlook** : en bas à droite (vue Courrier), boutons « − » et « + », curseur de 50 % à 300 % et pourcentage (un clic le ramène à 100 %). Il pilote le même zoom que les raccourcis existants (réglage mémorisé, appliqué à chaque message) et se met à jour quand le zoom change autrement.
- **Ruban (Fichier / Accueil / Envoi-réception…) sur le même fond gris que le volet des dossiers**, et titre « Evolution » avec son icône en blanc sur la barre de titre bleue.
- **Liste des messages : la corbeille de suppression rapide n'est rouge qu'au survol** du bouton ; le reste du temps, elle a la couleur normale du thème (elle était rouge en permanence).
- **Barre de titre bleue (#0078D4), comme Outlook** : dans les deux thèmes, avec icônes, titre, accès rapide et boutons de fenêtre en blanc, et la zone de recherche claire (fond blanc, texte sombre) au centre.
- **Courrier : trait de séparation plus marqué entre les panneaux et fond distinct pour le volet comptes + dossiers.** Les séparateurs (dossiers | liste | lecture) sont un trait de 2 pixels, d'une couleur propre à chaque thème, qui passe à l'accent au survol et au glissement. Le volet de gauche a un fond gris différent selon le thème (gris clair en thème clair, gris un peu plus clair que le fond en thème sombre).

### Corrigé

- **Mode sombre des messages : un message déjà conçu en sombre n'est plus inversé en clair.** Le lecteur lit les premières couleurs de fond déclarées par le message (bgcolor, background-color, background) ; si les fonds sombres dominent, le message garde ses couleurs et seules la marge de la page et la couleur de texte par défaut deviennent sombre / claire. Détection par heuristique (les scripts restent désactivés dans le lecteur) : un message mixte (cadre sombre, carte blanche) est traité selon la majorité de ses premiers fonds. À valider sur des messages réels.

- **Fenêtres secondaires : le thème choisi dans Paramètres › Affichage est appliqué** à la fenêtre de lecture d'un message, à celle de rédaction, à l'éditeur d'événement et à la fenêtre de récupération des éléments supprimés (contenu et boutons de la barre de titre). Elles suivaient seulement le thème de Windows. Le thème est réappliqué à chaque activation de la fenêtre, y compris après un changement de thème fait pendant qu'elle était ouverte.

## [1.3.1] — 2026-11-12

### Modifié

- **Mode sombre « intelligent » pour le contenu des messages** : en thème sombre, le message s'affiche avec un fond gris très foncé et un texte clair au lieu d'un rectangle blanc (comme Outlook sur iPhone). Le document est inversé en luminosité en gardant les teintes (liens et signatures bleus restent bleus, en plus clair) ; les images, vidéos et dessins sont remis dans leur état d'origine. Tout passe par CSS (les scripts restent désactivés dans le lecteur). S'applique à la fenêtre principale et à la fenêtre de lecture, suit le thème choisi en direct, et se désactive dans Paramètres › Courrier (« Messages en mode sombre »). Limite connue : un message déjà conçu en sombre est inversé en clair. À valider sur des messages réels.
- **En-tête de la liste des messages plus aéré** : boutons de filtre (catégorie, indicateur, pièces jointes, cette semaine) et de tri / regroupement sans cadre (le fond n'apparaît qu'au survol ou quand le filtre est actif), rangées plus resserrées, trait fin entre l'en-tête et la liste. Mêmes contrôles et mêmes fonctions. Dans la Boîte de réception prioritaire, les onglets « Prioritaire / Autres » et les filtres rapides (Tous / Non lus / Lus et icônes) sont sur une même ligne, séparés par un trait ; « Trier par / Grouper par » passe en dessous. Si le volet est trop étroit (moins de 520 pixels), les filtres passent sur leur propre ligne.
- **Calendrier : textures « Afficher comme » comme dans Outlook**, sur les blocs horaires et les bandeaux « journée entière » (vues Jour, Semaine, Mois) : *Disponible* (fond presque transparent, contour fin), *Travaille ailleurs* (points sur tout le bloc), *Provisoire* (fond atténué, barre latérale à hachures obliques), *Absent(e)* (barre latérale violette à hachures croisées), *Occupé(e)* inchangé. À valider à l'œil sur un vrai calendrier.
- **Liste des messages : la corbeille de suppression rapide au survol est rouge** (E81123), pour la distinguer des autres actions.

### Corrigé

- **Boutons de la barre de titre (réduire, agrandir, fermer) illisibles quand le thème choisi diffère de celui de Windows** : icônes presque invisibles et survol noir en thème clair sur un système sombre. Leurs couleurs suivent maintenant le thème choisi dans Paramètres › Affichage (fenêtre principale).
- **Passage du thème sombre au thème clair (ou l'inverse) : textes et fonds illisibles dans certains volets.** Les couleurs posées en code (titres de groupes des volets Calendriers et Carnets d'adresses, vue Tâches et barre des tâches, vue Courrier, annuaires, cartes des paramètres…) étaient lues dans les ressources de l'application, qui renvoient toujours le thème du démarrage : gris clair sur fond blanc après le passage au thème clair. Nouvelle fonction `ThemedBrush` (dictionnaire du thème réellement affiché) utilisée partout à la place, et les volets Calendriers, Contacts, Tâches et la liste des messages sont reconstruits au changement de thème. Les titres de groupes des volets de sources suivent le thème par simple opacité.

- **Catégories de courrier envoyées au serveur (Microsoft 365, IMAP).** Une catégorie posée sur un message n'était enregistrée qu'en local : le moteur appelait seulement `camel_folder_synchronize_message_sync`, qui télécharge le message sans envoyer les modifications. Le dossier est maintenant synchronisé après chaque changement de catégorie, ce qui envoie `categories` à Exchange Online (Outlook).

- **Reconnexion des comptes Microsoft 365 / Exchange Online sans jeton** : quand le jeton OAuth2 d'un compte est introuvable ou révoqué (« Secret OAuth2 non trouvé »), la connexion échouait en silence et aucune fenêtre ne s'ouvrait (seul Gmail redemandait une connexion). Tout échec de connexion d'un compte OAuth2 (hors erreur réseau ou annulation) émet désormais l'événement `oauth2-required` : la fenêtre de connexion Microsoft s'ouvre (authentification multifacteur comprise), avec le bandeau « Se connecter » si elle est annulée. (`core_session_report_connect_failure`, appelée par `core_ensure_connected`)

- **Vue « Non lus » : le message en cours de lecture ne disparaît plus.** Un message passé en lu (délai de lecture, sélection, menu) reste dans la liste filtrée « Non lus » jusqu'à un rafraîchissement (F5, F9, Maj+F9, bouton Relever), un changement de filtre ou de dossier, au lieu d'en être retiré à la première reconstruction de la liste, ce qui interrompait la lecture.
- **Microsoft 365 : le courrier du jour s'affiche même quand la première synchronisation d'un grand dossier est longue.** Un dossier sans jeton de synchronisation (boîte de réception de 16 800 messages après la migration du résumé en 1.3.0) était énuméré en entier, plusieurs minutes, et l'énumération interrompue à la fermeture de l'application recommençait à chaque lancement sans jamais atteindre les messages récents. Les 100 messages les plus récents sont maintenant lus et publiés en premier (avant même le calcul de la fenêtre, dont la requête « $skip » dépassait la minute sur 17 000 messages et est remplacée par une page « $top » de 1 000 messages), la fenêtre de synchronisation est enregistrée dès qu'elle est calculée, et le journal du moteur indique la fenêtre, les échecs de relève et les erreurs de la relève de fond (jusqu'ici ignorées).

## [1.3.0] — 2026-11-12

### Glisser-déposer sortant d'événements et de contacts, recréation d'un dossier local

- **Glisser un événement ou un contact vers l'Explorateur / le Bureau** : un bloc d'événement de la grille Jour / Semaine, une pastille du mois ou une ligne de la liste des contacts se glisse vers l'extérieur ; le fichier `.ics` (événement, avec ses fuseaux horaires) ou `.vcf` (vCard 3.0) est généré au début du glisser, dans le dossier temporaire de glisser-déposer (nettoyé au démarrage et à la fermeture), sous le nom de l'élément. Le moteur gagne un filtre facultatif `"uids"` dans les requêtes `evo_core_export_calendar` et `evo_core_export_contacts` (aucune fonction exportée en plus). (`MainWindow.DragExport.cpp`, `evo-core-export.c`)
- **Correction : un dossier local supprimé ne pouvait plus être recréé** (« Le dossier X existe déjà ») : la ligne du dossier restait, ou était réécrite par l'enregistrement différé du résumé, dans `folders.db` du magasin local alors que le dossier avait disparu du disque. La suppression garde désormais le dossier ouvert le temps que Camel nettoie ses données (`folder_delete_forgetting`), et la création purge une ligne périmée puis réessaie une fois (répare aussi les dossiers supprimés avant ce correctif). Vérifié par création / suppression / recréation sur le compte local. (`evo-core-folder-ops.c`)
- **`.pst` / `.ost`** : réévalué, toujours non réalisable (voir ROADMAP).

### MSI : propriétés AUTOUPDATE et REGISTERMAILTO

- **`AUTOUPDATE=0`** : le MSI écrit la stratégie `HKLM\SOFTWARE\Policies\EvolutionWin\DisableAutoUpdate = 1` (composant conditionnel, retiré à la désinstallation).
- **`REGISTERMAILTO=1`** : le MSI déclare EvolutionWin comme application de messagerie de la machine (mêmes clés que `Mailto.h`, côté HKLM) ; l'utilisateur la choisit ensuite dans les Applications par défaut.
- **Journal MSI** : la purge s'exécute désormais par `WixQuietExec` (action différée, sous l'identité de l'utilisateur qui désinstalle) : chaque élément supprimé (dossiers, identifiants) figure dans le journal `/l*v`, en plus de `%TEMP%\EvolutionWin-purge.log`. Le dossier de données et le journal sont passés au script par `EVO_LOCALAPPDATA` / `EVO_PURGELOG`. `PURGELOG` reste tracée.
- **Interface du MSI (WixUI)** : jeu complet des dialogues standard `WixUI_InstallDir` (`tools/msi/Evolution.UI.wxs`, extension `WixToolset.UI.wixext`, validation ICE sans erreur, installation silencieuse inchangée), sans page de licence, avec deux pages propres : « Fermeture d'Evolution » (installation interactive : fermer automatiquement ou ne pas fermer, pose `FORCECLOSE`, désormais déclarée avec le défaut `1`) et « Données d'Evolution » (désinstallation interactive en rouvrant le MSI : case « Supprimer aussi mes comptes et données », décochée au départ, pose `PURGEUSERDATA`). Limite : _Paramètres › Applications installées_ désinstalle sans interface, la case n'y apparaît pas. Interface en français uniquement. À valider sur une VM.
- **Pas de boîte « Fermer Evolution ? » ni de case de purge** : une interface MSI personnalisée exige le jeu complet de dialogues standard (ICE20 / ICE31) et la désinstallation depuis Paramètres n'affiche aucune interface ; raisons détaillées dans `deploy/DEPLOIEMENT.md`.
- MSI validé par ICE ; rien installé ni testé sur VM.

### Lecteur immersif et liens mailto:

- **Lecteur immersif** (`ImmersiveReader.h`, `MainWindow.Immersive.cpp`) : bouton « Lecteur immersif » du ruban Affichage du courrier ; le message s'affiche en plein écran, texte seul dans une colonne étroite, avec boutons A− / A+ (taille du texte), espacement des lignes et thème (clair, sépia, sombre), réglages mémorisés (`immersive.*`). Échap quitte ; les touches + - T L fonctionnent aussi. Document généré sans contenu distant, texte échappé et politique de sécurité de contenu.
- **Liens `mailto:`** (`Mailto.h`, `MainWindow.Mailto.cpp`) : Paramètres > Courrier > Liens de messagerie enregistre EvolutionWin comme application de messagerie Windows (clés `Software\Clients\Mail\EvolutionWin`, `RegisteredApplications`, protocole `mailto`, pour l'utilisateur courant) et ouvre « Applications par défaut ». Un lien reçu ouvre une rédaction préremplie (À, Cc, Cci, objet, corps ; décodage %XX UTF-8, sauts de ligne retirés des en-têtes). Si EvolutionWin est déjà ouvert, le lien lui est transmis (WM_COPYDATA) au lieu de lancer une seconde instance. `ComposeData` gagne le champ `bcc`.
- **Tests** : `tests/unit/test_immersive.cpp` (29 vérifications) et `tests/unit/test_mailto.cpp` (49).
- **Reste à valider à la main** : voir `VALIDATION.md`. L'option d'enregistrement `mailto:` à l'installation du MSI n'est pas faite.

### Déploiement d'entreprise : MSI silencieux avancé et stratégies de groupe

- **`FORCECLOSE`** (MSI, défaut `1`) : propriété publique documentée (`deploy/DEPLOIEMENT.md`). Elle conditionne la fermeture d'EvolutionWin et des services EDS ; `FORCECLOSE=0` désactive toute fermeture. Nouvelle action `CloseDependencies` (PowerShell, `deploy/msi/close-dependencies.ps1`, passée en base64 par `build-msi.ps1`) : ferme dans toutes les sessions `camel-index-control`, `gspawn-win64-helper` et les `msedgewebview2.exe` du dossier de données d'EvolutionWin (demande propre, 5 s, puis arrêt forcé).
- **`PURGEUSERDATA=1`** (désinstallation) : supprime les données de l'utilisateur qui désinstalle (`%LOCALAPPDATA%\EvolutionWin`, `%LOCALAPPDATA%\evolution`, cache `INetCache\evolution`, identifiants `Evolution-Data-Server:*`), jamais lors d'une mise à jour (`REMOVE="ALL" AND NOT UPGRADINGPRODUCTCODE`) ; journal dans `%TEMP%\EvolutionWin-purge.log`.
- **Stratégies de groupe** (`winui/app/Policy.h`, testé par `tests/unit/test_policy.cpp`) : lecture de `HKLM\SOFTWARE\Policies\EvolutionWin` puis, en repli, `HKCU\Software\Policies\EvolutionWin`. `DisableAutoUpdate` supprime la recherche au démarrage et grise le bouton de Paramètres › À propos ; la sous-clé `Settings` impose n'importe quel réglage de `settings.json` (priorité sur le fichier, écriture ignorée, liste du contenu distant grisée dans Confidentialité). Modèle d'administration ADMX/ADML (fr-FR, en-US) dans `deploy/policy`, copié dans `Evolution\policy` par le MSI.
- **Reste à valider** : installation, mise à jour et désinstallation silencieuses sur VM (dont plusieurs sessions), `PURGEUSERDATA`, GPO réelle. Non fait : boîte de dialogue interactive « fermer Evolution ? », case de purge dans l'interface du MSI, propriété MSI `AUTOUPDATE=0`.

### Exportation et importation de données

- **Exportation du courrier** (Fichier › Exporter des données…, `evo-core-mail-transfer.c`) : choix du compte, des dossiers (sélection multiple, sous-dossiers en option), du format (**mbox**, un fichier `<dossier>.mbox` par dossier, ou **EML**, un fichier par message) et d'une période (date de réception). L'arborescence du compte est reprise dans le dossier de destination. En arrière-plan, avec progression et annulation dans la barre d'état et rapport de fin (messages exportés, ignorés, en échec, bouton « Ouvrir le dossier »). Les contacts (vCard) et les agendas (iCalendar) passent par leurs assistants d'export existants, choisis dans la même fenêtre.
- **Importation** (Fichier › Importer des données…, aussi dans les rubans Contacts, Calendrier et Tâches) : fichier **mbox** ou message **.eml**, **dossier** (arborescence de fichiers mbox / .eml, **Maildir** et Maildir++), **profil Thunderbird** (détection automatique des dossiers `Mail` et `ImapMail` des profils, dossiers `X.sbd` recréés en sous-dossiers, index `.msf` ignorés), fichier **vCard** (carnet d'adresses au choix, encodage UTF-8 ou Windows-1252) et fichier **iCalendar** (agenda ou liste de tâches au choix, avec les fuseaux horaires). Les dossiers de destination sont créés au besoin ; les messages gardent leur date d'origine et leurs indicateurs (X-Mozilla-Status de Thunderbird, suffixe Maildir ; lus par défaut) ; les messages marqués supprimés, les contacts et événements déjà présents sont ignorés.
- **Format mbox** : variante mboxrd (les lignes « From » du corps sont protégées par un « > » supplémentaire, rétabli à la lecture, ce qui relit aussi les mboxo de Thunderbird).
- **Fichiers Outlook (.pst / .ost)** : non lus (format propriétaire, aucune bibliothèque libre n'est fournie avec la pile) ; l'assistant l'explique et indique la conversion en mbox avec `readpst`.
- **Tests** : `tests/unit/test_transfer.c` (9 suites : mbox, noms de fichiers, plage de dates, indicateurs, Thunderbird, vCard) et `tests/unit/test_datatransfer.cpp` (détection de profils Thunderbird, fichiers Outlook, dossier de destination) ; vérifié en plus de bout en bout sur le compte local (import mbox / arborescence Thunderbird / Maildir, export mbox et EML, filtre de période).
- **Reste à valider à la main** : voir `VALIDATION.md`. Non fait : glisser-déposer sortant d'événements (.ics) et de contacts (.vcf), import des `.pst` / `.ost`.

## [1.2.0] — en cours

### Mode hors connexion : file d'attente d'actions et résolution des conflits

- **File d'attente d'actions hors ligne** (`evo-core-offline-queue.c`, logique pure testée dans `evo-core-offline-queue-util.h`) : les suppressions, déplacements, copies et changements d'indicateurs (lu, drapeau, étiquettes) demandés hors connexion, ou qui échouent faute de réseau, sont journalisés sur disque (`%LOCALAPPDATA%\EvolutionWin\offline-queue.json`) et rejoués dans l'ordre au retour en ligne et à chaque relève. Les actions redondantes sont fusionnées (dernière valeur d'un indicateur, suppression qui annule les indicateurs en attente), les messages promis à la suppression ou au déplacement sont masqués de la liste. Réconciliation au rejeu : un message disparu du serveur rend l'action sans objet (abandonnée sans erreur) ; une erreur réseau interrompt le rejeu sans user les tentatives ; un refus définitif est retenté avec un délai croissant (30 s, 60 s...) puis l'action est conservée à l'état « abandonnée » pour être relancée ou annulée. Les envois hors ligne passaient déjà par la Boîte d'envoi (inchangé).
- **Actions en attente dans l'interface** : bouton « N actions en attente » dans la barre d'état (visible quand la file n'est pas vide) ouvrant la liste des actions et des envois en attente, avec **Annuler** par action (un indicateur est rétabli localement, un message supprimé ou déplacé réapparaît, un envoi quitte la Boîte d'envoi), **Tout annuler** et **Rejouer maintenant** ; bilan du rejeu dans la barre d'état.
- **Résolution des conflits (événements et contacts)** : un jeton de révision (ETag CalDAV / CardDAV, LAST-MODIFIED / REV, SEQUENCE, empreinte du contenu) est lu à l'ouverture de l'éditeur et vérifié à l'enregistrement après relève du serveur ; en cas de modification concurrente, la boîte de dialogue « Conflit de modification » montre les champs en désaccord et propose **Garder la version locale / distante / les deux** (la version locale devient alors un nouvel événement ou contact). Fonctions pures testées dans `evo-core-conflict-util.h` (`tests/unit/test_offline_queue.c`, 13 tests).
- **Reste à valider sur un compte réel** : rejeu après une vraie coupure IMAP / Microsoft 365, détection de conflit CalDAV / CardDAV / EWS (ETag), modifications d'événements et de contacts faites hors ligne (gérées par le cache des backends EDS, sans journal propre).

### Ajouté

- **Filtre anti-spam local (classificateur bayésien)** : Bogofilter et SpamAssassin n'existant pas sous Windows, le moteur embarque son propre classificateur (méthode de Robinson-Fisher, comme SpamBayes). Chaque message est réduit à des jetons (mots du corps et de l'objet, expéditeur et domaine, liens, extensions de pièces jointes, logiciel d'envoi) ; la base (`%LOCALAPPDATA%\EvolutionWin\spam.db`, texte, écriture atomique, élagage au-delà de 250 000 jetons) compte les messages indésirables et légitimes où chaque jeton apparaît. Le bouton « Indésirable » / « Non indésirable » (ruban, menu contextuel) fait apprendre le message avant son déplacement ; un message n'est jamais compté deux fois (suivi par Message-ID) et changer d'avis corrige l'apprentissage. Les nouveaux messages de la boîte de réception dont le score atteint le seuil (90 % par défaut, réglable de 50 à 99 %) sont déplacés dans Indésirables (événement `spam-filtered`, notification dans la barre d'état) ; les messages lus, suivis ou déjà déclarés légitimes ne sont jamais déplacés, et le classement n'est actif qu'après 20 messages appris de chaque sorte. Paramètres > Courrier > Courrier indésirable : activation, seuil, état de l'apprentissage, « Apprendre à partir de mes dossiers » (Indésirables et Boîte de réception de chaque compte) et « Réinitialiser l'apprentissage ». Nouvelles fonctions `evo_core_spam_configure / train / train_folder / score / stats / reset`. Logique pure testée dans `tests/unit/test_spam.c` (12 tests). Textes traduits en 7 langues. Reste à valider sur des comptes réels. (`evo-core-spam-util.h`, `evo-core-spam.c`, `MainWindow.Spam.cpp`, `Settings.Mail.Spam.xamlpart`)

- **Indexation plein texte locale** : un index inversé maison (sans dépendance, `evo-core-index-util.h`, testé unitairement) du corps des messages et des pièces jointes texte (TXT, CSV, HTML, JSON, XML, iCalendar…) est construit en tâche de fond sur le pool de fond du moteur (priorité réduite, cède la place aux requêtes de l'interface), un fichier par dossier dans `%LOCALAPPDATA%\EvolutionWin\index`. Seuls les messages déjà présents sur le disque sont lus (cache IMAP, dossiers locaux) : rien n'est téléchargé ; les PDF et documents Office ne sont pas extraits. L'index est tenu à jour à la relève (signal de changement du dossier) et par un parcours toutes les dix minutes. Le texte est replié en minuscules sans accents ; la requête exige tous les mots, chacun pouvant n'être qu'un début de mot. La recherche existante (portée dossier, sous-dossiers, compte, tous) s'en sert pour le corps des messages dès qu'un dossier est entièrement indexé, et se rabat sur la recherche Camel sinon (index désactivé, messages non téléchargés, comptes Microsoft 365). Paramètres > Avancé > Index de recherche : activation (réglage `search.fulltext-index`, activé par défaut), état d'avancement en direct (événement `index-progress`) et reconstruction. Nouvelles fonctions `evo_core_index_set_enabled`, `evo_core_index_status`, `evo_core_index_rebuild`. (`evo-core-index.c`, `evo-core-index-util.h`, `evo-core-search.c`, `CoreBridge.h`, `MainWindow.Index.cpp`, `Settings.Advanced.Index.xamlpart`, `tests/unit/test_fulltext_index.c`)

### Règles de messagerie

- **Éditeur de règles** (Paramètres > Courrier > Règles de messagerie) : critères multiples (expéditeur, domaine, objet, destinataires À / Cc, en-tête MIME au choix, pièce jointe ; comparaisons contient / ne contient pas / égal / commence / finit par ; « tous » ou « au moins un »), actions (déplacer, copier, marquer comme lu, drapeau, catégorie, supprimer), arrêt du traitement, portée par compte, ordre de priorité. Logique pure et testée dans `Rules.h`, persistance dans `RuleStore.h`, interface dans `MainWindow.Rules.cpp`.
- **Exécution à la réception** : à l'événement « nouveau courrier », les messages non lus de la boîte de réception, pas encore traités et datés après la création de la règle sont passés dans les règles (mémoire des messages traités, pour ne pas reprendre un message que l'utilisateur a remis dans la boîte). Le Cc et les en-têtes sont lus par `evo_core_get_message_headers` sans marquer le message comme lu. **Exécuter les règles maintenant** sur un dossier (Paramètres et menu contextuel du dossier).
- **Règle rapide** : clic droit sur un message > Créer une règle… (expéditeur et objet nettoyé préremplis, une action, application immédiate facultative, accès à l'éditeur complet).
- **Règles côté serveur** : règle « sur le serveur » envoyée à Exchange Online par Microsoft Graph (`evo_core_sync_server_rules`, règles de la boîte de réception préfixées « [Evolution] », seules remplacées) ou à un serveur IMAP par ManageSieve (`evo_core_managesieve_put` : STARTTLS, AUTHENTICATE PLAIN, PUTSCRIPT, SETACTIVE ; script généré par `ToSieve`). Les règles non convertibles (drapeau pour Graph, critères « commence / finit par », etc.) sont signalées.
- **Reste à valider sur un compte réel** : résolution des dossiers Graph par chemin Camel, noms de dossiers Sieve (séparateur, « Trash »), ManageSieve (certificat TLS, authentification PLAIN, mot de passe retrouvé dans le magasin de secrets), autorisation `MailboxSettings.ReadWrite` du compte Microsoft 365.
- **Tests** : `tests/unit/test_rules.cpp` (7 suites : critères, logique, règle rapide, sérialisation, conversion Graph, script Sieve, fonctions pures ManageSieve).

## [1.1.3] — 2026-11-11

### Ajouté

- **Catégories : synchronisation avec Microsoft 365 / Exchange Online et Gmail, dans les deux sens** : la reprise des catégories des comptes se fait automatiquement à la première ouverture de Paramètres > Catégories de chaque session (silencieuse, sauf s'il y a du nouveau). Inversement, les modifications faites dans Paramètres sont renvoyées aux comptes auxquels la catégorie est rattachée : création (choix du compte de destination à côté du champ d'ajout, « Locale » par défaut), changement de couleur, renommage et suppression (avec confirmation, puisqu'elle s'applique aussi au serveur). Microsoft 365 ne permettant pas de renommer une catégorie, le moteur la supprime puis la recrée ; la couleur est envoyée sous forme du préréglage Outlook le plus proche. Gmail impose une palette de couleurs de libellés : la couleur n'y est pas envoyée. Les échecs (droits manquants, réseau) sont signalés dans la barre d'état sans annuler la modification locale. Nouvelle fonction `evo_core_edit_mail_category`. (`evo-core-autoreply.c`, `CoreBridge.h`, `MainWindow.Categories.cpp`)
- **Mise en forme conditionnelle** : Paramètres > Catégories gagne un éditeur de règles de couleur automatique (activation, critère, valeur, couleur, priorité par ordre, suppression). Critères : expéditeur contient, domaine de l'expéditeur (sous-domaines inclus), objet / titre contient, importance haute ou basse, organisateur contient. La première règle active qui correspond s'applique : teinte de fond de la ligne dans la liste des messages ; couleur de l'événement dans toutes les vues du calendrier quand aucune catégorie n'est posée (une catégorie reste prioritaire). Règles conservées dans les réglages (`categories.format_rules`). Logique pure testée dans `ConditionalFormat.h`. (`ConditionalFormat.h`, `CategoryStore.h`, `MainWindow.Categories.cpp`, `MainWindow.MessageList.cpp`)
- **Copier / déplacer un dossier vers un autre compte : indicateurs conservés, progression, annulation et reprise** : `evo_core_transfer_folder` copie désormais les messages un à un (au lieu d'un transfert global sans retour), en arrière-plan. Chaque message part avec son `CamelMessageInfo` : indicateurs (lu, suivi), étiquettes / mots-clés et date de réception d'origine (INTERNALDATE IMAP) sont conservés quand le serveur de destination les accepte (Microsoft 365 fixe lui-même la date de réception). La barre d'état affiche « Transfert du dossier « X » : n/m » avec sa barre de progression (événement `progress` de type `transfer`) et le bouton d'annulation arrête le transfert. Les messages déjà présents à la destination (même Message-ID) ne sont pas recopiés : si le dossier existe déjà, une boîte propose « Fusionner » (reprise d'un transfert interrompu) ou « Renommer… ». Un message en échec n'arrête plus le transfert : le résultat indique copiés, déjà présents et en échec, et un déplacement ne supprime l'original que si tout a été copié sans échec ni annulation. Les messages marqués supprimés ne sont pas copiés. Nouveau paramètre `merge` ; textes traduits en 7 langues. Reste à valider sur des comptes réels (IMAP vers Microsoft 365, Gmail). (`evo-core-folder-ops.c`, `MainWindow.Folders.cpp`)

- **Contacts : pastilles de catégories sur la fiche** : la fiche d'un contact affiche sous son nom les pastilles de couleur de ses catégories (elles figuraient déjà dans la liste). (`MainWindow.Contacts.cpp`, `ContactsView.xamlpart`)
- **Catégories regroupées par comptes** : chaque catégorie mémorise les comptes où elle existe (`accounts` dans le registre, `GroupByAccount` dans `Categories.h`). La reprise des catégories Microsoft 365 / Gmail rattache chaque catégorie à son compte, y compris celles déjà connues localement. Paramètres > Catégories affiche un groupe repliable par compte (« Catégories locales » en premier) ; les menus Catégoriser (ruban, clic droit, événements) présentent les mêmes en-têtes. Une catégorie présente sur plusieurs comptes figure dans chaque groupe ; sans rattachement, l'affichage reste à plat. (`Categories.h`, `MainWindow.Categories.cpp`, `MainWindow.MessageActions.cpp`)
- **Catégories : reprise de celles des comptes Microsoft 365 / Exchange Online** : Paramètres > Catégories gagne le bouton « Reprendre les catégories des comptes ». Il lit la liste principale Outlook du compte (Microsoft Graph `/me/outlook/masterCategories`, nouvelle fonction `evo_core_get_mail_categories`) et ajoute au registre local les catégories absentes, avec leur nom et leur couleur d'origine (préréglages Outlook convertis en RGB) ; celles déjà présentes gardent leur couleur. Les comptes Gmail sont repris aussi : leurs libellés créés par l'utilisateur (API Gmail `users.labels`, couleur d'arrière-plan du libellé ; libellés système exclus). Les comptes d'un autre type sont ignorés. Lecture seule : les modifications locales ne sont pas renvoyées au serveur. (`evo-core-autoreply.c`, `MainWindow.Categories.cpp`)
- **Catégoriser : lien « Gérer les catégories… »** : le menu du bouton Catégoriser du ruban (et celui du clic droit sur un message) se termine par un lien qui ouvre directement Paramètres > Catégories. (`MainWindow.MessageActions.cpp`)
- **Écran de démarrage adapté aux petits écrans et plus soigné** : la fenêtre était dimensionnée en pixels physiques (460×270), donc rognée (logo coupé) sur un portable en échelle 125 % à 200 %. Sa taille (520×340) tient maintenant compte du DPI de l'écran et ne dépasse jamais 90 % de la zone de travail. Refonte visuelle : logo agrandi dans une vignette arrondie, titre plus grand, accroche « Messagerie, agenda, contacts et tâches », halo d'accentuation en haut, version en pied, apparition en fondu. (`SplashWindow.xaml`, `SplashWindow.xaml.cpp`)
- **Indicateur de progression pendant l'affichage d'une grosse liste** : « Afficher 500 messages de plus » et « Tout afficher » relisent puis reconstruisent la liste, ce qui occupe l'interface plusieurs secondes (4 s pour 8 000 messages) sans aucun signe d'activité, les barres de progression ne couvrant que la synchronisation avec le serveur. Le bandeau à barre de progression linéaire indique maintenant « Affichage des messages en cours… » pendant ce travail, affiché avant la reconstruction (travail lancé à priorité basse pour que le bandeau soit rendu d'abord) ; il suit deux états indépendants (synchronisation avec le serveur, affichage de la liste) et reste visible tant que l'un des deux est en cours.
- **Tâches : vue par comptes façon Outlook** : la vue Tâches gagne à gauche un volet « Mes tâches » qui range les listes sous leur compte (Exchange Online, Google, local…), avec le nombre de tâches ouvertes ; un clic sur un compte affiche toutes ses listes, un clic sur une liste n'affiche qu'elle. Dans « Toutes les tâches », les tâches sont groupées sous un en-tête repliable par compte (nom, adresse, nombre de tâches), et le badge de compte répété sur chaque ligne disparaît puisque l'en-tête le porte. Le titre de la vue suit la sélection. Remplace la liste déroulante « Toutes les listes ». (`MainWindow.Tasks.cpp`, `TasksView.xamlpart`)

- **Gmail, IMAP : « Afficher 500 messages de plus » et « Tout afficher »** : la liste d'un dossier ne montrait que les 500 messages les plus récents, même quand tous les messages étaient déjà en local (Gmail : plus de 8 000 dans la boîte de réception), sans aucun moyen de voir les suivants. Quand la liste est plafonnée, un pied de liste indique « Seuls les 500 messages les plus récents de ce dossier sont affichés (8492 au total). » avec « Afficher 500 messages de plus » (instantané, rien à télécharger) et « Tout afficher » (confirmation au-delà de 2 000 messages : la liste peut ralentir). La taille choisie est conservée pour le dossier tant qu'on y reste. `evo_core_get_folder_sync_info` renvoie aussi le nombre de messages en local (`count`) et la taille de liste par défaut (`default_max`) ; le même pied sert aux deux cas (Microsoft 365 : fenêtre de synchronisation ; autres comptes : liste plafonnée).
- **« Tout charger » à côté de « Charger 1 000 messages de plus »** : un second lien, en bas de la liste d'un dossier Microsoft 365 dont le serveur a des messages plus anciens, synchronise tous les messages du dossier (plus de limite). Une boîte de confirmation avertit avant que le chargement peut être très long (plusieurs minutes, voire davantage pour des dizaines de milliers de messages) et consomme de la bande passante ; EvolutionWin reste utilisable pendant le chargement, avec le bandeau de progression. `evo_core_extend_folder_sync` accepte `G_MAXUINT` pour « tout » (limite 0 : plus de fenêtre, état « tronqué » remis à zéro).
- **Invitations façon Outlook : date de réponse et mini-grille de la journée** : le bandeau d'une invitation de réunion affiche « Acceptée le 11.11.2026 09:16. » (ou « Provisoire le … », « Refusée le … »), date lue dans l'agenda Microsoft 365, et une mini-grille de la journée autour de la réunion : colonne des heures, réunion proposée en couleur d'accentuation, autres événements de l'agenda côte à côte quand ils se chevauchent, pour voir les conflits d'un coup d'œil. L'état de l'invitation (réponse, date de réponse, événements du jour) vient maintenant de Microsoft Graph (`/me/events` filtré sur l'`iCalUId`, puis `/me/calendarView`) pour les comptes Microsoft 365 : une ou deux requêtes, au lieu de plus d'une minute pour ouvrir les agendas EDS, qui restent le repli pour les autres comptes. Le résultat est mémorisé 10 minutes. Nouveaux textes traduits en 7 langues.
- **Microsoft 365 : première synchronisation limitée aux 1 000 messages les plus récents de chaque dossier, avec « Charger 1 000 messages de plus »** : la première énumération d'un gros dossier (plus de 10 000 messages) durait de longues minutes, ne se terminait pas si l'application était fermée avant, et les messages supprimés sur le serveur restaient donc dans la liste. Le fournisseur calcule la date du 1 000ᵉ message le plus récent (une seule requête d'un message) et ne synchronise que les messages reçus depuis cette date (`$filter=receivedDateTime ge …` sur la requête de synchronisation différentielle) ; les dossiers de moins de 1 000 messages restent entièrement synchronisés. La fenêtre est conservée dans l'en-tête du résumé du dossier (propriétés `sync-limit` et `sync-truncated` du dossier, nouvelle version du résumé : une seule resynchronisation par dossier à la mise à jour). En bas de la liste, « Seuls les 1000 messages les plus récents de ce dossier sont synchronisés. » et le lien « Charger 1000 messages de plus » étendent la fenêtre de 1 000 messages plus anciens (relève en fond, bandeau de progression) ; ils n'apparaissent que si le serveur a des messages plus anciens. Nouvelles fonctions `evo_core_get_folder_sync_info` et `evo_core_extend_folder_sync` ; la liste affiche autant de messages que la fenêtre (500 pour les autres comptes).

### Modifié

- **Ajout de compte en un seul écran** : l'assistant en deux étapes (adresse et nom, puis formulaire) est remplacé par une seule boîte de dialogue. On y saisit l'adresse, le nom complet et le nom du compte ; dès que l'adresse est complète (après 700 ms sans frappe, ou en quittant le champ), le type de compte et les serveurs sont détectés par `evo_core_detect_account` (fournisseurs connus, MX, Autodiscover, autoconfig, SRV) et le reste du formulaire (type, mot de passe, paramètres avancés IMAP / SMTP / EWS / OAuth2) apparaît déjà rempli. Le bouton « Ajouter » n'est actif que lorsque l'adresse est valide, qu'aucune détection n'est en cours et que les champs du type choisi sont utilisables (serveurs IMAP et SMTP, ou adresse EWS) ; une détection échouée ou supposée déplie les paramètres avancés pour les compléter à la main. Les réponses de détection obsolètes (adresse modifiée entre-temps) sont ignorées. Le bouton « Configuration manuelle » n'a plus lieu d'être : le type et les serveurs restent modifiables.

## [1.1.2] — 2026-11-11

Version corrective et de performance : démarrage et lecture des messages plus rapides, invitations de réunion, synchronisation Microsoft 365, photo de l'expéditeur et de l'annuaire.

### Ajouté

- **Bandeau de synchronisation du dossier avec indicateur de progression linéaire** : en ouvrant un dossier, la liste s'affiche depuis le cache local et la synchronisation avec le serveur se fait en fond ; un petit bandeau « Synchronisation du dossier en cours… » avec une barre de progression indéterminée s'affiche sous les filtres de la liste jusqu'à la fin de la relève. Le moteur signale désormais la fin de la relève d'un dossier (`folder-refreshed`) dans tous les cas, réussie ou non, y compris au premier chargement sans cache, pour que le bandeau ne reste jamais affiché ; une sécurité le retire au bout de 2 minutes.
- **La liste du dossier affiché se met à jour à la fin de la synchronisation en fond, par différence** : le moteur émet l'événement `folder-refreshed` quand la relève d'un dossier est terminée ; si c'est le dossier affiché, la liste relit le cache local (nouvelle fonction `evo_core_reload_messages`, qui ne relance pas de relève, donc pas de boucle) et n'applique que la différence : rien de changé = aucun travail ni clignotement ; seuls les indicateurs lu / suivi changés = lignes mises à jour en place ; messages ajoutés ou retirés = liste reconstruite (les regroupements par date et par discussion dépendent de l'ensemble), avec la sélection et la position de défilement conservées. Le lecteur n'est jamais rechargé : le message en cours de lecture reste affiché. Les événements rapprochés sont regroupés (400 ms). Les changements d'indicateurs seuls, jusque-là ignorés, sont maintenant pris en compte.
- **Indicateur de chargement dans le volet de lecture** : en cliquant sur un message qui n'est pas encore en cache local, le volet gardait le message précédent à l'écran jusqu'à l'arrivée du nouveau, ce qui laissait croire qu'il ne se passait rien. Un voile avec un indicateur d'activité recouvre désormais tout le volet (en-tête compris) tant que le message demandé n'est pas affiché ; il n'apparaît qu'après 150 ms pour qu'un message déjà en cache ne fasse pas clignoter l'écran, disparaît à la fin du chargement du document, et au plus tard après 2 s.
- **Mesure du temps de démarrage** : le moteur et l'interface écrivent des repères chronométrés (`démarrage +1234 ms : étape`, depuis la création du processus) dans `evo-core.log` : création du moteur, Camel, modules OAuth2, registre des sources, magasins, événement `ready`, première actualisation par compte, liste des comptes, `Initialize`, première liste de messages affichée. `tools\analyse-demarrage.ps1` en fait un tableau (temps cumulé, durée de chaque étape, étapes les plus longues). Nouvelle fonction `evo_core_trace`. Pendant les 90 premières secondes du processus, chaque requête du moteur qui attend au moins 300 ms dans la file (4 threads) ou s'exécute au moins 1 s est aussi journalisée avec son nom (`requête core_list_messages_run : attente 12000 ms, exécution 80 ms`), et les passes d'actualisation sont distinguées (rapide au démarrage du moteur, complète lancée par « Relève automatique au démarrage »).
- **Photo de l'expéditeur dans l'en-tête du message** : pastille ronde à gauche de l'expéditeur, comme dans Outlook, dans le volet de lecture et dans la fenêtre de message. La photo est cherchée dans l'annuaire du compte dont le domaine est celui de l'adresse (Microsoft 365 via Graph, Google Workspace via l'API People ; pas pour gmail.com), puis dans les contacts personnels ; sans photo, la pastille affiche les initiales du nom. Les résultats sont conservés dans un cache disque (`%LOCALAPPDATA%\EvolutionWin\photos`) : une photo une semaine au plus, l'absence de photo un jour ; un échec réseau ou de droits n'est jamais mémorisé. Nouvelle fonction `evo_core_get_sender_photo` (`evo-core-photos.c`), assistant `SenderPhoto.h`. Reste à valider sur Microsoft 365, Google Workspace et IMAP.

### Corrigé

- **Un message disparu du serveur est retiré tout de suite du cache local** : quand le serveur répond « introuvable » à la lecture d'un message, le moteur le supprime du résumé local du dossier et l'annonce (`folder-changed`), au lieu d'attendre la fin de la synchronisation complète du dossier, qui peut durer de longues minutes (boîte de réception de plus de 10 000 messages, environ 29 messages par seconde avec des pages de 100) et seule à détecter les messages disparus. L'invitation traitée dans Outlook disparaît donc de la liste au premier clic.
- **Microsoft 365 : la première synchronisation d'un gros dossier ne se terminait jamais (messages supprimés qui restaient dans la liste)** : sans jeton de synchronisation, le fournisseur lit tout le dossier par pages de 10 messages (10 par seconde dans le journal : `7411 → 7651 messages`), soit plus de dix minutes pour une boîte de réception de 8 000 messages ; le jeton n'est enregistré, et les messages disparus du serveur ne sont retirés, qu'à la fin de cette lecture. Une application fermée avant la fin annulait tout, et chaque lancement recommençait : la liste gardait des messages que le serveur n'a plus (invitation traitée dans Outlook) et les compteurs divergeaient. La synchronisation demande désormais des pages de 100 messages (`Prefer: odata.maxpagesize`, comme l'agenda avec 50 ; le serveur ramène la valeur à son maximum si elle est trop grande).
- **Le bandeau de synchronisation reste affiché jusqu'à la vraie fin** : le fournisseur répond immédiatement quand une relève du même dossier est déjà en cours, ce qui faisait disparaître le bandeau aussitôt. Le moteur suit maintenant les relèves en cours par dossier et n'annonce la fin (`folder-refreshed`) que quand la dernière est terminée.
- **Synchronisation du démarrage limitée aux dossiers de base** : la relève automatique du démarrage parcourait tous les dossiers de tous les comptes (des dizaines de milliers de messages : « Tous les messages » Gmail, Éléments supprimés…), ce qui durait plus d'une minute, retardait les suppressions et les nouveaux messages de la boîte de réception, et saturait le réseau. Elle ne relève plus que les dossiers de base (Boîte de réception, Éléments envoyés, Brouillons) et les dossiers ouverts ; les autres dossiers se synchronisent à l'ouverture (la liste s'affiche depuis le cache et la relève part en fond). La relève complète reste disponible (F9 / « Tous les dossiers »).
- **Message disparu du serveur : message clair et liste mise à jour** : la liste, affichée depuis le cache local, montrait encore un message que le serveur n'a plus (invitation traitée dans Outlook, message déplacé ou supprimé). Au clic, Graph répondait « not found » en bas de la fenêtre, sans autre effet. Le moteur renvoie maintenant « Ce message n'existe plus sur le serveur (déplacé ou supprimé) » et l'interface lance une relève du dossier : la liste applique la différence et retire le message. Les échecs de requêtes de l'interface sont désormais journalisés (`requête … en échec : …`), ce qui manquait pour le diagnostic.
- **Invitations : l'état réel (acceptée, provisoire, refusée, déjà dans l'agenda) s'affiche sans ralentir le message** : la recherche de l'événement dans l'agenda est sortie de la lecture du message. Le message et son bandeau s'affichent tout de suite ; l'état se complète ensuite en tâche de fond (nouvelle fonction `evo_core_find_invitation_event`, échéance de 60 s au lieu de bloquer le message), et le résultat est mémorisé 10 minutes par événement, donc les clics suivants sont instantanés. Auparavant, une recherche abandonnée à 2,5 s laissait croire qu'une invitation déjà acceptée attendait encore une réponse.
- **Un message n'est plus téléchargé deux fois à chaque sélection** : le préchargement du glisser-déposer (export `.eml`) partait au clic, en même temps que l'affichage, et téléchargeait le même message une seconde fois (3 à 9 s chacun), occupant les threads du moteur (`core_list_messages_run : attente 4431 ms`). Il est maintenant lancé 2,5 s après la dernière sélection, et l'export `.eml` passe par le pool des tâches de fond.
- **Invitations : l'analyse ne bloque plus le message pendant plus d'une minute** : le journal a mesuré 58 à 82 s pour « analyse de l'invitation ». La limite de 2,5 s ne vérifiait le temps qu'entre deux agendas, alors qu'un seul appel d'agenda (ouverture d'un agenda Microsoft 365 dont le service n'est pas démarré) peut bloquer bien plus longtemps, le volet de lecture restant sur l'indicateur de chargement. Un minuteur annule désormais l'appel d'agenda en cours à l'échéance de 2,5 s ; le journal indique `invitation : recherche de l'événement abandonnée après N ms` quand elle est interrompue.
- **Message affichant seulement une ligne de séparation MIME (`--_000_…`), sans corps ni bandeau d'invitation** : à chaque sélection, l'affichage et le préchargement du glisser-déposer lisent le même message en parallèle. `camel_folder_get_message_sync` consulte d'abord le cache du dossier ; le cache Microsoft 365 ne tenait pas compte d'un téléchargement en cours et renvoyait le fichier encore incomplet, d'où un message tronqué (le même message, complet, s'analysait correctement). Le cache répond maintenant « absent » tant que le message est en cours de téléchargement, ce qui fait attendre la fin du téléchargement à la seconde lecture (correctif dans `camel-m365-folder.c`).
- **La pause de la synchronisation ne ralentit plus tout quand une requête reste bloquée** : une lecture de message restée bloquée 168 s faisait attendre 3 s la synchronisation avant chaque dossier. Seule l'activité récente (4 s après le début d'une requête de l'interface) compte désormais.
- **Invitations et annulations de réunion : le corps du message s'affiche sans attendre** : pour un message contenant une invitation ou une annulation, le moteur cherchait l'événement dans tous les agendas activés, l'un après l'autre (jusqu'à 5 s par agenda, le temps de démarrer le service de l'agenda), avant de renvoyer le message : le volet de lecture restait vide pendant plusieurs dizaines de secondes. La recherche se limite désormais à l'agenda par défaut et aux agendas du compte qui a reçu le message, avec un budget de 2,5 s au total ; l'acceptation d'une invitation garde la recherche complète. Le journal indique `lecture d'un message : analyse de l'invitation N ms` au-delà de 500 ms.
- **Les actions de l'utilisateur passent avant la synchronisation en fond** : cliquer sur un message pendant la synchronisation du démarrage pouvait mettre très longtemps, la synchronisation et la lecture se disputant le serveur et la base de Camel. La synchronisation (relève des comptes et des dossiers, relève d'un dossier en arrière-plan) fait désormais une pause entre deux étapes tant qu'une requête de l'interface s'exécute (pause bornée à 3 s, la synchronisation avance toujours), et ses threads tournent en priorité réduite. Un dossier ouvert hors connexion depuis le cache garantit maintenant la connexion avant une action sur le serveur (lecture d'un message, etc.). Diagnostic : le journal indique `lecture lente d'un message : ouverture et connexion N ms, téléchargement N ms` (au-delà d'1 s) et `requête lente …` pour les requêtes de l'interface très lentes après le démarrage.
- **Écran de démarrage : il reste jusqu'à la première liste de messages** : il se fermait dès que le moteur était prêt, sur une fenêtre vide avec un indicateur de chargement. La fenêtre principale est préparée derrière l'écran de démarrage, puis affichée quand la liste des messages du dossier restauré est affichée (ou en cas d'erreur, ou s'il n'y a aucun compte ni dossier à afficher, ou au bout de 20 s au plus). Le repère `interface : fenêtre principale affichée (raison)` est ajouté au journal de démarrage.
- **Démarrage : les derniers messages s'affichent depuis le cache local, la mise à jour part en fond** : l'ouverture d'un dossier pour en afficher la liste attendait la connexion au serveur (7 s pour Microsoft 365, 4 s pour Gmail), alors que Camel garde déjà le résumé des messages en local. La liste s'ouvre désormais depuis le cache sans connexion (IMAP et Microsoft 365 savent ouvrir un dossier hors connexion) et la relève du serveur démarre aussitôt en tâche de fond ; au premier lancement d'un compte (aucun cache), la connexion reste faite avant la première relève. Les actions sur le serveur (lire, déplacer, supprimer…) se connectent comme avant.
- **Démarrage : la liste des messages n'attend plus les tâches de fond** : le journal des requêtes lentes a montré que la liste des messages du dossier affiché attendait 15 s dans la file du moteur (4 threads), occupée par les deux passes d'actualisation (30 s chacune) et par la découverte des calendriers, alors que son exécution ne prend qu'1 s. Les tâches de fond lentes (relève, découverte des calendriers et groupes de calendriers, relève d'un dossier en arrière-plan) ont désormais leur propre pool de threads. Les connexions aux serveurs sont en outre sérialisées par compte et non plus globalement : la connexion lente d'un compte (Microsoft 365 : 7 s, Gmail : 4 s) ne retarde plus l'affichage d'un autre. À la fermeture, l'attente des requêtes en cours est ramenée à 1,5 s et la fenêtre est masquée tout de suite.
- **Fermeture de l'application : plus de gel de plusieurs secondes** : à la fermeture, le moteur attendait la fin de toutes les requêtes en cours (synchronisation d'un gros dossier Gmail, connexion Microsoft 365…), sur le thread de l'interface, ce qui pouvait durer plusieurs dizaines de secondes. L'arrêt annule désormais les opérations, abandonne les requêtes encore en file, n'attend les requêtes en cours que 4 secondes au plus (au-delà, le moteur n'est pas libéré et le processus se termine) et ne lance plus de nouvelle requête. La boucle de relève sort aussi dès l'annulation. La durée de l'arrêt est journalisée dans `evo-core.log` (`arrêt : début`, `requêtes terminées en N ms`, `moteur libéré en N ms`).
- **Écran de démarrage : il attend le moteur** : une minuterie de secours de 6 secondes fermait le splash et ouvrait une fenêtre vide si le moteur (evo-core) n'était pas encore prêt. Le splash reste désormais affiché jusqu'à l'événement `ready` (ou à une erreur, ou à une demande de connexion) ; la minuterie, portée à 90 secondes, ne sert plus qu'en cas de blocage total du moteur.
- **Photo de l'annuaire Microsoft 365 : lecture par l'identifiant du profil** : la photo était demandée avec `/users/{adresse e-mail}/photo/$value`. Quand l'adresse diffère du nom d'utilisateur principal (ex. adresse `prenom.nom@…`, UPN `abc@…`), Graph consulte alors la boîte Exchange, sans photo (404 `ImageNotFound`), au lieu du profil Entra. L'identifiant est désormais résolu d'abord (`/users?$filter=mail eq '…'`) et la photo lue par `/users/{id}/photo/$value`, l'adresse restant en secours. Chaque étape est journalisée. Validé sur le tenant EVAM : photos et fiches complètes affichées.
- **Pastille « Erreur de connexion » bloquée après suppression d'un compte** : l'état de connexion d'un compte supprimé restait en mémoire et gardait la pastille rouge alors que tous les comptes listés étaient connectés. Les états des comptes disparus sont désormais purgés au rechargement de la liste des comptes, et la pastille est recalculée (nouvelle méthode `RefreshConnectionIndicator`).
- **Diagnostic des échecs de connexion Microsoft 365** : quand la connexion d'un compte échoue, le journal `evo-core.log` indique l'utilisateur réel du jeton (Graph `/me`) et l'état de sa boîte de réception.
- **Reconnexion d'un compte : mauvais utilisateur dans le navigateur** : la page de connexion OAuth2 (Microsoft 365, Google) ne recevait pas l'adresse du compte (`login_hint`) et le navigateur réutilisait la session déjà ouverte, par exemple un compte administrateur. Le jeton était alors émis pour un autre utilisateur, d'où l'erreur « ErrorItemNotFound : Default folder Inbox not found » après la recréation du compte. L'adresse du compte est désormais imposée dans l'URL de connexion.
- **Annuaire Microsoft 365 : photo et fiche complète** : la connexion Microsoft 365 ne demandait que `User.ReadBasic.All`, ce qui limitait la fiche de l'annuaire au nom et à l'adresse (fonction, service, téléphones, bureau absents) et faisait répondre 404 à la lecture de la photo (`/users/{id}/photo/$value`). Les portées `User.Read.All` et `ProfilePhoto.Read.All` sont ajoutées à `MICROSOFT365_SCOPE` (evolution-ews). **Le consentement de l'administrateur du tenant est requis**, puis le compte doit être reconnecté pour renouveler le jeton. Reste à valider sur le tenant réel.

- **Mise à jour automatique : l'application se ferme pour installer** : après le téléchargement et le contrôle de l'installeur, l'application laissait tourner le client pendant l'installation (fichiers verrouillés). Un avertissement s'affiche désormais (« Installer et fermer » / « Annuler » : les messages en cours de rédaction non enregistrés seront perdus), puis l'application se ferme normalement dès que l'installeur est lancé.

## [1.1.1] — 2026-11-11

Version corrective : glisser-déposer des messages, fenêtre de choix du dossier, copie de dossiers entre comptes et fiabilité de la liste des messages.

### Corrigé

- **Glisser-déposer d'un message sur un dossier** : le déplacement ne fonctionnait pas (la liste n'exportait que des fichiers `.eml` et l'arborescence n'acceptait aucun dépôt). Déposer un ou plusieurs messages sur un dossier d'un compte les y déplace ; le dossier survolé est surligné à la couleur d'accentuation, de façon stable (sans clignotement), et le surlignage disparaît à la sortie ou au dépôt. Les vues unifiées et les dossiers de recherche ne sont pas des destinations. Le glisser vers l'Explorateur Windows (export `.eml`) reste possible.
- **Glisser-déposer : aperçu et conversations** : l'aperçu translucide du texte du message, illisible, est supprimé : seul le pointeur reste visible pendant le glisser. Glisser l'en-tête d'une conversation déplace tous les messages du fil (repliée ou dépliée) ; un message glissé hors de la sélection est bien celui déplacé. Un dépôt refusé est consigné dans `errors.log` pour faciliter le diagnostic.
- **Suppression d'un message : le voisin reste non lu** : après une suppression ou un déplacement, le message suivant, sélectionné automatiquement, n'est plus marqué comme lu (il disparaissait de la liste avec le filtre « Non lus »). Il s'affiche dans le volet de lecture et reste non lu tant que l'utilisateur ne le sélectionne pas lui-même.
- **Suppression / déplacement d'un message : la liste ne se recharge plus** : le rechargement complet qui suivait faisait perdre le défilement et le message en cours de lecture. Un retrait déjà affiché ne recharge plus la liste ; les autres rechargements silencieux (nouveau message, actualisation) conservent la barre de défilement et la sélection, y compris dans les vues unifiées.
- **« Tout marquer comme lu » : la liste se met à jour** : après l'action (menu contextuel d'un dossier), les messages du dossier affiché, ou inclus dans la vue unifiée affichée, passent en lu à l'écran immédiatement ; il fallait auparavant actualiser la liste.

### Ajouté

- **Fenêtre de choix du dossier pour Déplacer / Copier** : « Déplacer vers » et « Copier vers » (clic droit sur un message ou un dossier, « Autre dossier… » du ruban) ouvrent une fenêtre qui présente les dossiers **par compte**, dans une arborescence repliable, avec une **zone de recherche** (les dossiers correspondants restent affichés avec leurs parents). Boutons « Déplacer ici » (ou « Copier ici ») et « Annuler » ; un double-clic valide aussitôt. Les destinations sans effet (dossier affiché, parent actuel, le dossier lui-même et ses sous-dossiers) ne sont pas sélectionnables. Remplace les longs sous-menus (`MainWindow.FolderPicker.cpp`).
- **Dossier à la racine d'un compte** : « Nouveau dossier à la racine du compte… » dans le menu contextuel de chaque dossier et bouton « Nouveau dossier racine » dans l'onglet Dossier du ruban (il fallait créer un sous-dossier puis le déplacer). Le menu d'un compte propose toujours « Nouveau dossier… ». La racine d'un compte est aussi une destination de la fenêtre de choix.
- **Déplacer / copier un dossier vers un autre compte** : nouvelle fonction du moteur `evo_core_transfer_folder`. Le dossier est copié avec ses sous-dossiers et tous ses messages ; un déplacement supprime l'original (messages, sous-dossiers, abonnement) seulement une fois toute la copie réussie, et refuse les dossiers spéciaux. Si un dossier de même nom existe à la destination (casse ignorée), une boîte propose de le renommer ; annuler n'effectue rien. Dans un même compte, le renommage existant est conservé. À valider sur des comptes réels (Exchange Online, Gmail) avant usage sur des données importantes.

## [1.1.0] — 2026-11-07

- **Corrections issues de la validation** : les boutons du bandeau « Contenu externe bloqué » sont empilés (plus de bouton tronqué) ; une conversation dépliée peut de nouveau être repliée, et un clic sur une conversation repliée affiche son message le plus récent ; un cache de traduction mémorisait à tort les textes introuvables (libellés vides).
- **Reporté à la 1.2.0** : boîte d'archivage en ligne (*In-Place Archive*, non exposée par Microsoft Graph) et gestion des autorisations déléguées Exchange Online (pas d'API Graph pour FullAccess / SendAs / SendOnBehalf) ; la gestion des délégués Gmail est codée et reste à valider sur un compte Google Workspace.

- **Téléchargement hors connexion avec progression** : le bouton « Synchroniser maintenant » de la boîte « Synchronisation hors connexion… » enregistre les réglages puis télécharge les messages manquants du compte (ou du dossier) selon l'état de chaque dossier et la limite d'ancienneté (`evo_core_offline_sync_now`). La barre d'état affiche « Téléchargement hors connexion : dossier (n/m) » avec sa barre de progression, puis « Synchronisation hors connexion terminée » ; la boîte mémorise et affiche le dernier résultat (date, messages téléchargés, échecs).

- **Délégations et autorisations (Gmail / Google Workspace)** : clic droit sur un compte › « Délégations et autorisations… » : liste des délégués avec leur état (accepté, en attente, refusé, expiré), ajout par adresse, révocation avec confirmation. Moteur : `evo_core_list_delegates`, `evo_core_add_delegate`, `evo_core_remove_delegate` (API Gmail `settings.delegates`, portée `gmail.settings.sharing` ajoutée à la connexion Google ; comptes déjà connectés à reconnecter) ; interface : `MainWindow.Delegates.cpp`. Pour Microsoft 365, un message explique que les droits (accès complet, Envoyer en tant que, Envoyer de la part de) se gèrent dans le centre d'administration Exchange (aucune API Graph). À valider sur un compte Google Workspace.

- **Synchronisation hors connexion par compte et par dossier** : nouvelle entrée « Synchronisation hors connexion… » au clic droit d'un compte (téléchargement des dossiers pour le mode hors connexion, limite d'ancienneté en jours, semaines, mois ou années : `CamelOfflineSettings`) et d'un dossier (comme le compte / toujours / jamais : `CamelOfflineFolder`). Moteur : `evo_core_get_offline_sync` et `evo_core_set_offline_sync` (`evo-core-offline-sync.c`) ; interface : `MainWindow.OfflineSync.cpp`. Le téléchargement effectif dépend du protocole (IMAP) ; à valider sur un compte réel.

- **Traduction complète de l'interface** : tous les textes affichés (C++ et XAML, environ 1 600 libellés) sont désormais traduits en anglais, allemand, italien, espagnol, portugais et néerlandais. Les textes sont identifiés par leur libellé français (clé `T_<hachage>` calculée automatiquement, `I18n::KeyFor`), `Tr(L"…")` et le nouveau `Fmt(Tr(L"… {0} …"), {…})` (phrases à valeurs, sans fragments concaténés) ; les textes statiques du XAML sont traduits à l'ouverture des fenêtres par `UiTranslate.h`. L'outil `tools\i18n-sync.py` (`check`, `merge`, `extract`, `missing`) contrôle que chaque texte existe dans les 7 catalogues ; `check` est exécuté par `tools\run-tests.bat`. Documentation : `TRANSLATIONS.md` et `llm.md`.

- **Envoi « De la part de » (Send on Behalf)** : pour chaque boîte partagée Microsoft 365 ouverte, la liste « De : » de la rédaction propose une entrée supplémentaire « … — de la part de (Send on Behalf) » : le message part par le compte d'origine avec `From:` = adresse de la boîte partagée et `Sender:` = identité de l'utilisateur (clé JSON `on_behalf_of` de `evo_core_send_message`, champ `shared_owner` de `evo_core_list_accounts`). Libellé traduit dans les 7 langues (`Compose_FromSendOnBehalf`). À valider sur un tenant réel (droit « Send on Behalf » accordé).

> Version mineure : les fonctionnalités ajoutées depuis la 1.0.1 (boîtes partagées, Boîte de réception prioritaire, favoris, dossiers de recherche, fenêtre d'événement, rappels, Google Meet, chiffrement S/MIME…) dépassent le cadre d'un correctif ; la 1.0.2 n'a jamais été publiée.

### Signature et chiffrement des courriels (S/MIME natif Windows)

Les boutons de signature et de chiffrement ne fonctionnaient pas du tout : ils
s'appuyaient sur GnuPG et sur NSS, absents du portage Windows. Ils sont remplacés
par un module S/MIME natif (`evo-core-crypto.c`, CryptoAPI / CNG de Windows), conçu
pour qu'un utilisateur non technique n'ait rien à configurer :

- **Deux boutons seulement dans la rédaction : « Signer » et « Chiffrer »** (au lieu de
  quatre boutons PGP / S/MIME). Un message en langage clair explique la situation :
  création automatique du certificat personnel, destinataires dont le certificat est inconnu.
- **Certificat personnel automatique** : il est pris dans le magasin Windows « Personnel »
  d'après l'adresse du compte (certificat d'entreprise, carte à puce ou fichier `.pfx` déjà
  installé inclus) ; à défaut, un certificat auto-signé (RSA 2048, SHA-256, 5 ans) est créé
  à la première signature, sa clé privée restant dans le fournisseur de clés de Windows.
- **Signature** : `multipart/signed` avec signature CMS détachée (lisible par Outlook,
  Thunderbird, Apple Mail, etc.). **Chiffrement** : `application/pkcs7-mime` (AES-256) pour
  tous les destinataires **et** pour l'expéditeur, afin que la copie dans Envoyés reste lisible.
- **Certificats des destinataires appris automatiquement** : chaque message signé valide reçu
  mémorise le certificat de son expéditeur (magasin « Autres personnes ») ; on peut ensuite lui
  écrire chiffré sans aucune importation manuelle.
- **Lecture transparente** : déchiffrement automatique et vérification de la signature (détachée
  ou opaque), avec contrôle que l'adresse du certificat correspond à l'expéditeur et détection
  de toute altération. Bandeau de sécurité en langage clair (vert : vérifié ; bleu : contenu
  intact mais certificat auto-signé ou d'une autorité inconnue ; orange : problème), dans le
  volet de lecture et dans la fenêtre de message.
- Nouvel export `evo_core_crypto_check` (prévérification à la rédaction) ; tests unitaires des
  primitives (signature, altération, chiffrement, mauvais destinataire) sur magasin en mémoire.
- Limites actuelles : OpenPGP / GnuPG, chiffrement natif Exchange Online (OME / IRM), Gmail CSE,
  récupération des certificats depuis l'annuaire GAL et recherche WKD restent à faire (cf. TODO §7).

### Ajouté

- **Documentation et standardisation des traductions (`TRANSLATIONS.md`, `LLM.md`)** :
  - Création du guide de référence [`TRANSLATIONS.md`](TRANSLATIONS.md) décrivant l'architecture MRT Core, l'arborescence des fichiers `.resw`, les conventions de nommage des clés et l'utilisation de `Tr(fr, en, resourceId)` / `x:Uid`.
  - Ajout d'une consigne impérative dans [`LLM.md`](LLM.md) (§6.3) imposant la mise à jour systématique de l'ensemble des catalogues de ressources (`fr-FR`, `en-US`, `de-DE`, `it-IT`, `es-ES`, `pt-PT`, `nl-NL`) lors de tout ajout ou modification d'interface.
- **Infrastructure de ressources localisées (.resw / MRT Core) et support multilingue complet** :
  - Création des catalogues de ressources `.resw` pour l'ensemble des langues cibles (`fr-FR`, `en-US`, `de-DE`, `it-IT`, `es-ES`, `pt-PT`, `nl-NL`), alignés sur la terminologie officielle des fichiers `.po` d'Evolution (GNOME).
  - Intégration de toutes les ressources dans `winui/app/EvolutionWin.vcxproj` (`<PRIResource>`) pour compilation automatique dans `resources.pri` via `makepri.exe`.
  - Ajout du module de chargement de chaînes `winui/app/I18n.h` (`I18n::GetString`) encapsulant `Microsoft::Windows::ApplicationModel::Resources::ResourceLoader` avec repli gracieux en mémoire.
  - Extension du helper `Tr(fr, en, resourceId = nullptr)` pour raccorder en continu les libellés de l'interface aux identifiants de ressources externes (dossiers spéciaux, actions de menu, boîtes de dialogue, portées de recherche).
- **Localisation et choix de langue dans le MSI (`UILANGUAGE`)** :
  - Support de la propriété publique WiX `UILANGUAGE` lors de l'installation ou du déploiement silencieux (`msiexec /i Evolution-<version>-x64.msi /qn UILANGUAGE=de-DE`, GPO / Microsoft Intune).
  - Écriture de la langue machine choisie dans la base de registre `HKLM\Software\Evolution-WindowsPort\UILanguage`.
  - Prise en compte transparente au lancement de l'application (`App.xaml.cpp` / `MainWindow.Helpers.h`) comme langue par défaut tant qu'aucune surcharge n'a été sélectionnée dans les Paramètres utilisateur.
  - Ajout des langues portugais (`pt-PT`) et néerlandais (`nl-NL`) dans la sélection des Paramètres ainsi que dans le formatage multilingue des en-têtes de citation et préfixes de réponse/transfert.
- **Traductions dynamiques de l'interface (bilingue français / anglais)** :
  - Traduction des dossiers spéciaux de l'arborescence (`SpecialFolderName` : Boîte de réception / Inbox, Brouillons / Drafts, Éléments envoyés / Sent Items, Éléments supprimés / Deleted Items, Archive, Courrier indésirable / Junk Email, Boîte d'envoi / Outbox).
  - Traduction des menus contextuels de dossiers et de comptes (Marquer tout comme lu, Vider la Corbeille, Nouveau dossier, Renommer, Déplacer vers, Copier vers, Supprimer le dossier, Exporter, Notifications de dossier, Ordre des dossiers).
  - Traduction des boîtes de dialogue de confirmation (Vider le dossier / Supprimer définitivement).
  - Traduction des textes d'aide contextuels du champ de recherche (`UpdateSearchPlaceholder` selon la portée et le module actif) et des info-bulles de navigation / badges de non-lus.
- **Événement privé** : case « Privé » dans la fenêtre d'événement (création et modification), enregistrée dans la propriété `CLASS:PRIVATE` ; Exchange Online la traduit en sensibilité « privé » (détails masqués aux personnes avec qui le calendrier est partagé). Lecture du réglage à l'ouverture d'un événement existant (champ `private` de `evo_core_get_event`).
- **Réunion Google Meet** : case « Réunion en ligne Google Meet » (icône Google Meet) dans la fenêtre d'un nouvel événement d'un calendrier Gmail, exclusive avec Teams ; après la création, `evo_core_add_google_meet` ajoute le lien par l'API Google Agenda (`conferenceData.createRequest`, jeton OAuth2 du compte) et les participants reçoivent la mise à jour. À valider sur un compte Gmail.
- **Rappels d'événements** : le rappel d'un événement (« x minutes avant », défini dans la fenêtre d'événement) déclenche une notification Windows (titre, délai restant, heure, lieu) ; contrôle toutes les 30 secondes des événements des 25 prochaines heures (occurrences d'événements périodiques comprises), rappels déjà émis mémorisés (pas de répétition, même après redémarrage) ; respecte les réglages « Activer les rappels », son et durée d'affichage (persistante : bouton « Ouvrir » / « Fermer »). Le champ `reminder_minutes` est maintenant fourni par `evo_core_list_events`.
- **Boîte aux lettres partagée Microsoft 365** : clic droit sur un compte Microsoft 365 › « Ouvrir la boîte d'un autre utilisateur… » ; un compte courrier est créé avec les identifiants du compte d'origine et l'emprunt d'identité Exchange Online (`use-impersonation`), l'adresse d'expédition est celle de la boîte partagée (`evo_core_add_microsoft365_account`, clé JSON `impersonate_user`) ; une connexion Microsoft est demandée une fois. La fenêtre propose d'ouvrir aussi l'agenda et les contacts de la boîte (`shared_calendar`, `shared_contacts` ; droits d'accès à part) ; « Fermer la boîte partagée » (clic droit) retire le compte après confirmation ; dans la fenêtre de rédaction, la boîte partagée est proposée dans « De : » (mention « Send As » : envoi avec son adresse, copie dans ses éléments envoyés). `evo_core_list_accounts` fournit le champ `shared`. « De la part de » (Send on Behalf) n'est pas géré. À valider sur un tenant réel avec une boîte partagée (droit « FullAccess »).
- **Récupération des éléments supprimés (Exchange Online)** : clic droit sur un compte Microsoft 365 › « Récupérer les éléments supprimés du serveur… » ; fenêtre redimensionnable listant le dossier des éléments récupérables (Microsoft Graph, 100 plus récents) avec les colonnes Objet, Supprimé le, De, Reçu et Envoyé à (tri par colonne, filtre, sélection multiple, « Sélectionner tout »), puis restauration dans la Boîte de réception ou suppression définitive des éléments sélectionnés (`evo_core_list_recoverable_items`, `evo_core_restore_recoverable_items`, `evo_core_purge_recoverable_items`) ; fonctionne aussi pour une boîte partagée. À valider sur un tenant réel.
- **Rejoindre une réunion en ligne** : dans la fenêtre d'un événement existant, bouton « Rejoindre la réunion Teams / Google Meet / en ligne » (icône du service) quand un lien Teams, Google Meet ou Zoom figure dans la description, le lieu ou l'URL de l'événement (champs `online_meeting_url` et `online_meeting_kind` de `evo_core_get_event`).
- **Afficher comme (états d'Outlook)** : liste « Afficher comme » de la fenêtre d'événement avec les cinq états d'Outlook (Disponible, Travaille ailleurs, Provisoire, Occupé(e), Absent(e)), enregistrés dans `TRANSP` et `X-MICROSOFT-CDO-BUSYSTATUS` (champ `show_as` de `evo_core_create_event`, `evo_core_modify_event` et `evo_core_get_event`) ; le module Microsoft 365 (evolution-ews) transmet maintenant ces cinq états à Exchange Online (`showAs`) et les relit.
- **Fenêtre d'événement façon Outlook** : la création et la modification d'un événement ouvrent une fenêtre redimensionnable (fond Mica et barre de titre aux couleurs de l'application) avec une barre de commandes : Enregistrer (Ctrl+S), Supprimer, Créer une tâche liée à l'événement, Fermer ; Afficher comme, Rappel, Périodicité (aucune, quotidienne, hebdomadaire, mensuelle, annuelle, intervalle, nombre d'occurrences ; champ `rrule`) ; Classer (catégories, aussi affichées dans le formulaire), Privé, Importance haute / faible (champ `importance`, propriété `PRIORITY`). Le formulaire occupe toute la largeur : titre, participants, heure de début et de fin avec « Rendre périodique », emplacement, réunion en ligne et invitations, grande zone de description. Une règle de périodicité personnalisée existante est conservée tant qu'on ne la modifie pas.
- **Menu contextuel des événements** : clic droit sur un événement de la grille ou de la liste › Ouvrir, Classer (catégories), Afficher comme, Privé, Importance (`evo_core_list_events` fournit `private`, `show_as` et `importance`).
- **Liens cliquables** : les adresses web (http://, https://) des messages en texte brut (et du mode « texte brut » du lecteur) deviennent des liens qui s'ouvrent dans le navigateur par défaut du système ; dans la fenêtre d'un événement, les adresses de la description sont listées sous la zone de description comme liens cliquables.
- **Boîte de réception prioritaire (Focused Inbox)** : dans la Boîte de réception d'un compte Microsoft 365, onglets « Prioritaire » / « Autres » d'après le classement d'Exchange Online (`evo_core_list_inbox_classification`, 1000 messages « Autres » les plus récents) ; clic droit sur un message › « Déplacer vers Autres / Prioritaire » et « Toujours déplacer vers… » (règle mémorisée pour l'expéditeur, `evo_core_set_message_classification`) ; réglage par compte (clic droit sur le compte › « Boîte de réception prioritaire », activé par défaut). Les onglets affichent le nombre de messages non lus (« Prioritaire (3) », « Autres (12) »), mis à jour à la lecture d'un message. Sans effet pendant une recherche. À valider sur un tenant réel.
- **Liste des messages façon Outlook** : le nom du dossier n'est plus répété au-dessus de la liste (il figure dans le volet des dossiers) ; les messages triés par date sont regroupés sous des en-têtes repliables / dépliables d'un clic (Aujourd'hui, Hier, jours de la semaine en cours, Semaine dernière, Il y a deux semaines, Il y a trois semaines, Mois dernier, Avant le mois dernier ; nombre de messages entre parenthèses ; option « Regrouper par date » du menu « Grouper par ») ; trait fin entre deux messages et espacement plus aéré ; le bouton « Envoyer/Recevoir » de la liste est supprimé (il reste dans le ruban) et les raccourcis F5, F9 et Maj+F9 restent actifs.
- **Calendrier : double clic pour ouvrir un événement** : la fenêtre d'un événement (grille Jour / Semaine / Mois et vue Liste) s'ouvre au double clic, plus au simple clic ; auparavant le second clic d'un double clic passait la fenêtre au second plan. Les fenêtres d'événement et d'éléments récupérables sont maintenant rattachées à la fenêtre principale (propriétaire) : elles restent au premier plan, au-dessus d'elle.
- **Favoris du courrier** : section « Favoris » en tête du volet des dossiers (dossiers de n'importe quel compte, avec leur nombre de non lus) ; clic droit sur un dossier › « Ajouter aux favoris » / « Retirer des favoris », et « Monter / Descendre dans les favoris » pour réordonner ; liste mémorisée dans les réglages (`mail.favorites`) ; la section n'apparaît que s'il y a au moins un favori.
- **Dossiers de recherche enregistrés** : groupe « Dossiers de recherche » en bas du volet des dossiers ; clic droit › « Nouveau dossier de recherche » avec des modèles (Messages non lus, Messages marqués, Avec pièces jointes, Gros messages de plus de 5 Mo, Messages d'une personne) ou « Personnalisé… » (nom, critères, portée : tous les comptes ou un compte), puis « Modifier » / « Supprimer » ; un dossier s'ouvre comme une vue multi-comptes (chaque message garde son compte et son dossier). La recherche de messages accepte les opérateurs `is:unread`, `is:read`, `is:flagged`, `has:attachment`, `larger:<octets>` et `from:<texte>`, combinables avec des mots libres ; avec un opérateur, la corbeille et les indésirables sont ignorés et l'index des dossiers est utilisé (rapide sur de gros dossiers).
- **Icône Teams** sur la case « Réunion en ligne Microsoft Teams ».

### Corrigé

- **Création d'événement : « Accès refusé » (RemoteCalendarAccessDenied)** : un nouvel événement était créé dans le calendrier « actif », qui pouvait être un calendrier partagé en lecture seule. La fenêtre d'événement propose maintenant la liste « Calendrier » (calendriers du compte, hors calendriers de personnes), pré-sélectionne le calendrier actif ou par défaut, et un calendrier qui refuse l'écriture est mémorisé en lecture seule, écarté des propositions, avec un message qui explique comment en choisir un autre.
- **Groupes de calendriers vides** : « Autres calendriers », « Tous les calendriers de groupe » et les autres groupes Outlook sans calendrier ne sont plus affichés (ils venaient du compte Outlook, pas du code).
- **Bandeau des réponses automatiques** plus visible : gravité « Avertissement » (fond ambre) au lieu d'« Information ».

## [1.0.1] — 2026-11-05

### Corrigé

- **Groupes de calendriers Outlook vides** : une personne déjà ajoutée à la main (« Personnes et équipes… ») n'apparaissait pas dans le groupe Outlook où elle figure (Team Infra N2, etc.) : le dédoublonnage se faisait sur l'adresse seule ; il se fait maintenant sur l'adresse et le groupe, la personne apparaît dans chacun de ses groupes.

## [1.0.0] — 2026-11-05

> Les points codés mais pas encore validés à la main sur un compte réel sont listés dans [`VALIDATION.md`](VALIDATION.md) ; les corrections seront livrées en versions 1.0.x.

### Ajouté

- **Synchronisation automatique des groupes de calendriers** : à l'ouverture de l'application, en tâche de fond, les groupes Outlook (noms par Graph, membres par EWS) sont synchronisés sans ouvrir la vue Calendrier ; un anneau de progression à côté du titre « Calendriers » signale la synchronisation ; un groupe vide indique simplement qu'il ne contient aucun calendrier.
- **Import des groupes de calendriers d'Outlook par EWS** : bouton « Importer mes groupes Outlook (équipes, salles…) » dans « Personnes et équipes… » ; l'application lit la navigation des calendriers de la boîte (dossier Common Views, evo_core_list_nav_calendars) avec un jeton EWS dérivé du jeton de renouvellement du compte, retrouve l'adresse de chaque membre dans l'annuaire et les affiche, en lecture seule, dans leurs groupes sous le compte. Première utilisation : Microsoft exige une autorisation de l'utilisateur pour l'accès EWS (page ouverte par la boîte d'autorisation, evo_core_get_ews_consent_url) ; selon la stratégie du tenant, l'accord d'un administrateur peut être nécessaire. Mode de test : evo-core-test.exe --nav.
- **Calendriers : groupes Outlook, cases de groupe, création par sélection** : les groupes de calendriers Outlook du compte (Salles, Team Infra N2, Autres calendriers, Calendriers des contacts...) sont affichés sous le compte (evo_core_list_calendar_groups ; Graph n'expose que leur nom, pas leurs membres : les groupes d'équipes et de salles apparaissent vides) ; les personnes ajoutées se rangent dans un groupe (équipe, groupe Outlook ou nom libre) ; une case par groupe coche / décoche tous ses calendriers d'un coup ; éléments en retrait sous leur compte ; clic ou glisser dans la grille Jour / Semaine (ou clic dans une case du mois) pour créer un événement sur le créneau ; la case « Réunion en ligne Microsoft Teams » reste dans la fenêtre de création (bouton du ruban retiré).
- **Calendriers : groupes pliables et calendriers Exchange Online affichés d'eux-mêmes** : chaque compte de la liste des calendriers (et des carnets d'adresses) se plie / se déplie d'un clic (état mémorisé) ; les calendriers de personnes ajoutés depuis l'annuaire restent dans la partie de leur compte ; les calendriers Exchange Online déjà présents sur le compte (partagés, de personnes, d'équipes) sont affichés automatiquement la première fois qu'ils sont vus (décochés ensuite, ils le restent).
- **Réunion en ligne Microsoft Teams (ROADMAP v1.0.0)** : case « Réunion en ligne Microsoft Teams » dans la fenêtre d'un nouvel événement (le bouton du ruban a été retiré) (calendrier Exchange Online) ; l'événement est créé avec la propriété `X-M365-ONLINE-MEETING` (`evo_core_create_event`, clé JSON `online_meeting`), que le backend Microsoft 365 transforme en réunion Teams (`isOnlineMeeting`, `teamsForBusiness`) ; le lien de visio est ajouté à l'invitation par Exchange Online. À valider sur un tenant réel.
- **Réponses automatiques : lisibilité** : zones de message à hauteur égale, couleurs et alignement explicites, boîte plus large.
- **Annuaire de l'organisation par compte, fiche enrichie (retours de tests)** : lien « Annuaire de l'organisation » sous chaque compte Microsoft 365 / Google (`evo_core_search_gal_account`), adresse postale, autres numéros (2e téléphone, fax) et photo de profil (Graph `/photo/$value` via `evo_core_get_gal_photo`, URL publique pour Google) dans la fiche.
- **Calendriers de personnes et d'équipes (Exchange Online)** : boîte « Personnes et équipes… » (Calendriers Exchange Online) : mon équipe (responsable, collaborateurs directs, via `evo_core_list_team`) et recherche dans l'annuaire ; les calendriers cochés sont lus en direct par Microsoft Graph (`evo_core_list_person_events`, lecture seule, uniquement si la personne a partagé son calendrier) et fusionnés dans la vue Calendrier. Limites : collègues du même responsable, salles et groupes Microsoft 365 exigent des portées OAuth2 supplémentaires (consentement administrateur).
- **Invitations aux participants** : la fenêtre d'événement propose le compte de messagerie expéditeur et l'envoi des invitations (iTIP `REQUEST`, `evo_core_send_event_invitations`) pour les agendas dont le serveur n'envoie pas lui-même les invitations (agenda local, abonnements) ; Exchange Online et Google Agenda les envoient côté serveur.
- Dossiers : les dossiers spéciaux sont affichés en tête dans l'ordre Boîte de réception, Éléments envoyés, Brouillons (puis Corbeille, Archives, Indésirables), avec leurs icônes distinctives.
- **Aperçu PDF et HTML des pièces jointes (ROADMAP v1.0.0, TODO section 6)** : les PDF sont rendus page par page en images (`Windows.Data.Pdf`, 60 pages max, aucun code actif) ; les pages HTML / HTM s'affichent dans un WebView2 isolé (scripts désactivés, navigation et ressources distantes bloquées par CSP) ; les `.eml` joints s'affichent en texte brut. Nouveaux types `Pdf` et `Html` dans `DetectAttachmentPreviewKind`, 1 test unitaire de plus.
- **Suivi des messages (ROADMAP v1.0.0, TODO section 7)** : libellés Urgent / À traiter / À répondre / Pour information / En attente, échéances (aujourd'hui, demain, cette semaine, semaine prochaine, sans date), « Marquer comme terminé » et « Effacer le suivi », depuis le menu contextuel et le bouton « Suivi » du ruban. Nouvelle fonction native `evo_core_set_follow_up` (71 exports) stockant les étiquettes Camel `follow-up`, `due-by`, `completed-on` ; icône colorée dans la liste (rouge si urgent ou en retard, vert si terminé) avec info-bulle libellé + échéance. Fonctions pures dans `winui/app/FollowUp.h`, 1 test unitaire de plus.
- **Accusés de lecture et de réception (ROADMAP v1.0.0)** : à l'ouverture d'un message portant `Disposition-Notification-To` (ou `Return-Receipt-To`) et non encore traité, un bandeau du volet de lecture propose « Envoyer » / « Ne pas envoyer » (avertissement si l'adresse de l'accusé n'est pas celle de l'expéditeur). Nouveau réglage Paramètres › Confidentialité › Accusés de lecture (`mail.read-receipt-policy` : toujours demander par défaut, ne jamais envoyer, toujours envoyer) ; aucun envoi automatique sans le réglage explicite « toujours envoyer », et même alors une adresse d'accusé étrangère au domaine de l'expéditeur reste soumise à confirmation. Nouvelle fonction native `evo_core_send_read_receipt` (72 exports) : construit un vrai MDN RFC 8098 (`multipart/report; report-type=disposition-notification`, partie lisible français/anglais + `message/disposition-notification` avec `Reporting-UA`, `Final-Recipient`, `Original-Message-ID`, `Disposition: manual-action/MDN-sent-manually; displayed`), l'envoie via le SMTP du compte du message et pose l'étiquette Camel `$MDNSent` (aussi posée par « Ne pas envoyer ») pour ne plus le reproposer. À la réception, les accusés (`multipart/report` disposition-notification) sont reconnus par `evo_core_get_message` (champ `mdn`) et affichés « Accusé de lecture : lu par X le … » ; `receipt_to` et `mdn_sent` sont aussi renvoyés (rien n'est proposé pour un brouillon ni pour ses propres messages). Fonctions pures dans `winui/app/Receipts.h` et `winui/core/evo-core-mdn.h` (anti-injection d'en-têtes), textes français et anglais selon la langue d'affichage, 3 tests unitaires de plus.
- **Traitement des invitations iCalendar (ROADMAP v1.0.0, TODO `#demo-invitations`)** : à l'ouverture d'un message contenant une partie `text/calendar` (Outlook, Gmail, Evolution), `evo_core_get_message` renvoie un résumé `invitation` (méthode `REQUEST` / `CANCEL` / `REPLY`, UID, SEQUENCE, titre, début / fin, journée entière, lieu, périodicité, organisateur, participants, ma réponse, présence dans l'agenda). Un bandeau du volet de lecture (même mécanisme que les accusés de lecture) affiche titre, date et heure locales, lieu et organisateur, avec les boutons **Accepter / Provisoire / Refuser** et la case « Envoyer une réponse à l'organisateur » (décochée = « sans envoyer de réponse »), l'état déjà répondu, « Réunion annulée » avec **Retirer de l'agenda**, et « X a accepté la réunion » pour une réponse reçue. La nouvelle fonction asynchrone `evo_core_respond_invitation` met à jour l'agenda sans doublon (UID et SEQUENCE : ajout, remplacement par une version égale ou plus récente, conservation d'une version plus récente, retrait pour un refus ou une annulation), fixe le `PARTSTAT` du participant correspondant à l'identité du compte, envoie la réponse iTIP `METHOD:REPLY` (multipart/alternative, texte lisible + `text/calendar; method=REPLY`) par le SMTP du compte et mémorise la réponse sur le message (étiquette Camel `evo-invite-response`) ; la vue Calendrier est rafraîchie. Logique pure testée dans `winui/core/evo-core-itip.h` (lecture, décision, génération du REPLY, repli, anti-injection) et `winui/app/Invitations.h` ; `Tr(fr, en)` est désormais partagée dans `MainWindow.Helpers.h`. Limites : l'envoi réel et les agendas Microsoft 365 / Gmail restent à valider sur compte réel ; une occurrence isolée d'une série n'est pas ajoutée à l'agenda (la réponse part quand même) ; « Proposer un nouvel horaire » n'est pas traité.

- **Réponses automatiques d'absence, Microsoft 365 et Gmail (ROADMAP v1.0.0 §3, TODO section 3, `#demo-reponses-auto`)** : nouvelles fonctions natives asynchrones `evo_core_get_auto_reply` / `evo_core_set_auto_reply` (73 exports, module `evo-core-autoreply.c`) lisant et écrivant `{"enabled", "external_audience": "none|known|all", "start", "end", "subject", "internal_message", "external_message"}` (dates en secondes Unix, 0 = sans limite) : Microsoft 365 via Microsoft Graph (`mailboxSettings/automaticRepliesSetting`, états `disabled` / `alwaysEnabled` / `scheduled`), Gmail via `users.settings.getVacation` / `updateVacation`, avec le jeton OAuth2 de la collection du compte (renouvelé par EDS) ; erreurs en français pour IMAP générique, Exchange sur site (EWS) et portée OAuth2 manquante (HTTP 401/403). La portée `MailboxSettings.ReadWrite` remplace `MailboxSettings.Read` dans le service OAuth2 Microsoft 365 d'evolution-ews (à recompiler : `tools\build-ews.bat`) et `gmail.settings.basic` est ajoutée à la demande de connexion Google par `evo_core_oauth2_begin` ; les comptes déjà connectés doivent être reconnectés. Côté interface, la boîte « Réponses automatiques » (menu du compte et bouton du ruban Fichier, `MainWindow.AutoReply.cpp`, fonctions pures dans `AutoReply.h`) lit les réglages sur le serveur et propose bascule activé / désactivé, période optionnelle (date et heure), audience externe, messages interne / externe en texte brut (message unique et objet pour Gmail) et enregistrement avec retour d'état ; chaînes en français et en anglais ; le bouton _Désactiver_ du bandeau d'alerte désactive désormais les réponses sur le serveur. Fonctions pures (dates ISO 8601, audiences, validation) dans `evo-core-autoreply-util.h`, 4 tests unitaires de plus. **Reste à valider sur un compte réel** (tenant Microsoft 365, compte Gmail) ; Exchange sur site (EWS), Sieve et éditeur HTML non traités.

- **Carnet d'adresses global (GAL), Microsoft 365 et Google Workspace (ROADMAP v1.0.0 §2, TODO `#demo-gal`)** : nouvelle fonction native asynchrone `evo_core_search_gal` (module `evo-core-gal.c`, fonctions pures dans `evo-core-gal-util.h`) qui interroge l'annuaire de l'organisation de chaque compte compatible avec le jeton OAuth2 de sa collection : Microsoft 365 / Exchange Online via Microsoft Graph (`GET /users?$search="displayName:x" OR "mail:x"`, en-tête `ConsistencyLevel: eventual` ; jeu complet de champs fonction / service / société / bureau / téléphones, repli sur le jeu de base si la portée `User.ReadBasic.All` seule est accordée), Google Workspace via l'API People (`people:searchDirectoryPeople`, portée `directory.readonly` ajoutée à la demande de connexion par `evo_core_oauth2_begin` : les comptes Google déjà connectés doivent être reconnectés). Résultat `[{"name", "email", "given_name", "family_name", "title", "department", "company", "office", "phone", "mobile", "account", "provider"}]`, une entrée par adresse ; les comptes joignables répondent même si un autre échoue, erreurs en français (aucun compte compatible, jeton, 401 / 403). Côté interface : le bouton « Annuaire de l'organisation » de la vue Contacts (`MainWindow.Gal.cpp`, fonctions pures dans `Gal.h`) bascule la liste sur l'annuaire (recherche dès 2 caractères après une pause de 350 ms) et affiche la fiche en lecture seule (fonction, service, société, téléphones, bureau, compte d'origine ; boutons Modifier / Supprimer masqués, _Écrire un message_ conservé) ; l'autocomplétion des destinataires de la rédaction complète ses suggestions avec l'annuaire à partir de 3 caractères (pause de 400 ms, sans doublon d'adresse, étiquette « Annuaire »). Chaînes en français et en anglais ; fonction exportée de plus (76 exports au total) ; 2 tests unitaires de plus côté moteur (`test_gal_helpers`, 7 cas) et côté interface (`test_gal`, 3 cas). **Reste à valider sur un tenant réel** (Microsoft 365, Google Workspace) ; Exchange sur site (EWS `ResolveNames`) non traité, sélecteur de destinataires indépendant (bouton _À…_) non traité.

- **Vues unifiées multi-comptes : Boîte de réception unifiée et dossiers globaux Envoyés, Brouillons, Corbeille (ROADMAP v1.1.0 §3, TODO section 11)** : un groupe « Tous les comptes » apparaît en tête de l'arborescence dès qu'au moins deux comptes distants sont activés ; il propose la *Boîte de réception unifiée*, *Tous les éléments envoyés*, *Tous les brouillons* et *Tous les éléments supprimés*. Chaque vue fusionne, triés du plus récent au plus ancien, les messages du dossier de même rôle de chaque compte (rôles résolus comme dans l'arborescence : serveur, dossier configuré, nom usuel) ; le compte d'origine est affiché sur chaque ligne et le compteur de non lus de la Boîte de réception unifiée suit les boîtes des comptes. Choix technique : agrégation côté moteur (nouvelle fonction native asynchrone `evo_core_list_unified`, module `evo-core-search.c`, et `core_find_role_folder` dans `evo-core-folders.c`) plutôt que `CamelVeeFolder`, qui exigerait un `CamelVeeStore` et une synchronisation de résumés de plus ; les messages restent ceux de leur dossier réel, donc lire, marquer, suivre, déplacer, copier, archiver, supprimer, répondre, enregistrer ou glisser un message agit sur son compte et son dossier d'origine. Les identifiants affichés sont composites (`uid`, compte, dossier) pour rester uniques d'un compte à l'autre (`CoreBridge` n'en transmet que l'uid réel au moteur) ; cela corrige aussi les collisions d'uid IMAP dans les résultats de recherche hors dossier courant. Les changements des dossiers sources rechargent la vue affichée ; la recherche élargie depuis une vue unifiée porte sur tous les comptes. Fonctions pures dans `UnifiedViews.h` (tests unitaires dans `test_helpers.cpp`).

### Modifié

- **Refactorisation du XAML de la fenêtre principale** : `MainWindow.xaml` (5 800 lignes) est découpé en un gabarit (`winui/app/xaml/MainWindow.xaml.in`, ~570 lignes) et 37 fragments `xaml/*.xamlpart` (barre de titre, rubans par module, volets du courrier, vues Calendrier / Contacts / Tâches, une catégorie ou section par fichier pour les Paramètres, barre des tâches, barre d'état) ; `tools\assemble-xaml.ps1`, appelé au début de chaque build par `EvolutionWin.vcxproj`, réassemble `MainWindow.xaml` à l'identique (fichier généré, ignoré par git). Aucun changement du code C++ : les éléments nommés restent des membres de `MainWindow`.
- **Messages d'état compacts** : les messages temporaires (confirmations, erreurs, relevés de courrier) ne s'affichent plus dans une grande barre de notification mais sur une ligne dans la barre d'état du bas (icône de gravité, texte tronqué avec infobulle, bouton de fermeture, disparition automatique : 7 s, 12 s pour un avertissement, 20 s pour une erreur).
- **Refactorisation du moteur `evo-core`** : le fichier monolithique `winui/core/evo-core.c` (13 200 lignes) est découpé en 25 fichiers par domaine fonctionnel (`evo-core-session.c`, `-accounts.c`, `-account-setup.c`, `-account-cloud.c`, `-detect.c`, `-oauth2.c`, `-folders.c`, `-folder-ops.c`, `-messages.c`, `-search.c`, `-message-read.c`, `-message-actions.c`, `-refresh.c`, `-send.c`, `-drafts.c`, `-signatures.c`, `-calendar.c`, `-tasks.c`, `-contacts.c`, `-sources.c`, `-export.c`, `-events.c`, `-requests.c`, et `evo-core.c` pour le cycle de vie) ; chaque fonction publique est placée à côté de son exécutant `core_*_run`. Les types et fonctions internes partagés sont déclarés dans le nouvel en-tête privé `evo-core-private.h` ; l'API publique (`evo-core.h`) et le comportement sont inchangés (code déplacé à l'identique, 71 exports ABI et suites de tests validés).

## [0.9.8] — 2026-11-04

> Note : la validation de bout en bout de la collection `microsoft365` (calendriers et contacts) exige un tenant réel et reste à faire ; la création de la collection et les paramètres sont déjà en place.

### Ajouté

- Calendrier : bouton _Actualiser_ qui synchronise les agendas distants (`evo_core_refresh_calendars`) et sélecteur de rappel (VALARM) dans la fenêtre d'événement.
- **Modification directe et synchronisation des contacts distants (ROADMAP v0.9.8, TODO section 3)** :
  - Ajout de la fonction native `evo_core_modify_contact` dans `winui/core/evo-core.c` et déclaration dans `winui/core/evo-core.h`, permettant la mise à jour bidirectionnelle des fiches (`full_name`, `email`, `phone`, `org`, `notes`) sur le serveur de carnet d'adresses via `e_book_client_modify_contact_sync`.
  - Intégration de la méthode `ModifyContact` dans `CoreBridge.h` réacheminant la réponse asynchrone sur le thread WinUI.
  - Ajout des boutons « Modifier le contact » dans le volet de détail des contacts et sur le ruban Contacts › Accueil (`OnEditContactClick`).
  - Boîte de dialogue modale `ShowEditContactDialogAsync` avec préremplissage des données actuelles du contact et rafraîchissement immédiat de la liste après sauvegarde.
  - Couverture par test unitaire de contrat JSON dans `tests/unit/test_evo_core_contracts.c` et validation de l'ABI DLL (68 symboles exportés).

- **Groupes de calendriers Exchange Online / Microsoft 365 (TODO section 13)** : l'extension de source `Microsoft365 Folder` conserve le nom du groupe de calendriers Graph (`group-name`) ; `evo_core_list_sources` expose `backend` et `group_name` ; l'actualisation des agendas redécouvre d'abord les calendriers côté serveur ; le volet des calendriers regroupe les sources par compte et par groupe (« Équipe de ... ») et la boîte « Depuis Exchange Online… » permet de cocher les calendriers à afficher.
- **Fenêtre d'édition d'événement complète et fuseaux horaires (ROADMAP v0.9.8, TODO section 13)** : la fenêtre d'événement permet d'éditer les participants (adresses séparées par « ; », réponses existantes conservées) et de choisir le fuseau horaire (noms IANA, heures murales envoyées au moteur, VTIMEZONE ajouté à l'agenda) ; les événements en TZID sont relus dans leur fuseau. Le moteur (`event_apply_times_and_attendees`) gère désormais la journée entière à la création.
- **Téléchargement et contrôle d'intégrité des mises à jour (ROADMAP v0.9.8, TODO section 1)** : « Télécharger et installer » (fenêtre de nouvelle version et bandeau de la page À propos) récupère le MSI joint à la Release GitHub dans `%LOCALAPPDATA%\EvolutionWin\updates` avec barre de progression et annulation ; l'empreinte SHA-256 est calculée au fil du flux et comparée au fichier `.sha256` publié (obligatoire ; fichier supprimé en cas de différence), puis la signature Authenticode est validée par `WinVerifyTrust` (signature invalide : refus ; installeur non signé : confirmation explicite) avant de lancer `msiexec /i`. Fonctions pures dans `winui/app/UpdateIntegrity.h`, couvertes par 4 tests unitaires.
- **Gmail / Google Workspace : agenda et contacts (ROADMAP v0.9.8, TODO section 3)** : l'ajout d'un compte Gmail crée la collection Google (CalDAV / CardDAV, même jeton OAuth2). Pour les comptes déjà configurés, nouvelle fonction native `evo_core_enable_google_services` (69 → 70 exports) et bouton « Activer le calendrier et les contacts » dans la liste des comptes : elle active les services de la collection Google existante ou crée une collection dédiée (sans courrier) puis lance la connexion Google pour accorder les nouvelles portées.

- **Regroupement par discussion (ROADMAP v1.0.0, TODO section 5)** : `evo-core` expose pour chaque message l'empreinte Camel de son `Message-ID` (`msgid`) et celles de `In-Reply-To` / `References` (`refs`). Le module pur `winui/app/ConversationThreads.h` rassemble les messages d'une même discussion (identifiants cités, réponses à un message absent, repli sur l'objet normalisé « Re: / TR: / AW: … »). Avec le bouton « Conversations » du ruban, la liste n'affiche que le premier message de chaque fil, avec un bouton replier / développer et le nombre de messages et de non lus ; le message sélectionné reste visible. 1 test unitaire de plus.

### Prévu (cf. ROADMAP.md)

- **Comptes & Services distants (TODO section 3, ROADMAP v0.9.8)** : validation de bout en bout de la synchronisation des calendriers et contacts Microsoft 365 (Microsoft Graph) et Google Workspace (Google People API / CardDAV).
- **Calendrier & Événements (TODO section 13, ROADMAP v0.9.8)** : fenêtre d'édition d'événement complète, gestion des fuseaux horaires, alertes et actualisation bidirectionnelle.
- **Application & Déploiement (TODO section 1, ROADMAP v0.9.8)** : téléchargement en tâche de fond des mises à jour MSI depuis GitHub Releases avec vérification d'intégrité SHA-256.

- **Catégories unifiées (ROADMAP v1.1.0 §2, TODO section 17, `#demo-categories`)** : un registre unique « nom → couleur » (`winui/app/Categories.h`, logique pure testée dans `tests/unit/test_categories.cpp`) est maintenant partagé par les courriels, les contacts, les tâches et les événements du calendrier. Il est enregistré dans `settings.json` (clé `categories.registry`) via `CategoryStore.h`. Nouvelle page **Paramètres › Catégories** : créer, renommer, choisir la couleur (sélecteur de couleur) et supprimer une catégorie, rétablir la palette standard. Côté moteur (`evo-core`), les événements et les contacts exposent et acceptent désormais leurs catégories (`CATEGORIES` iCalendar / vCard), `evo_core_modify_event` devient une modification partielle (seuls les champs présents sont modifiés) et la nouvelle fonction `evo_core_set_contact_categories` remplace les catégories d'un contact. Les courriels continuent d'utiliser les étiquettes Camel. L'affectation se fait depuis le menu contextuel « Catégoriser » des listes de messages, de tâches, de contacts et d'événements (liste et grilles Jour / Semaine / Mois), avec pastilles de couleur dans les listes de tâches, de contacts et d'événements ; les blocs d'événements du calendrier prennent la couleur de leur première catégorie. Limites connues : renommer ou supprimer une catégorie ne modifie pas les éléments déjà classés ; la synchronisation avec la liste principale de catégories Microsoft 365 n'est pas faite ; les pastilles de la fiche détaillée d'un contact ne sont pas encore affichées.

- **Filtres par catégorie dans les listes (ROADMAP v1.1.0 §2, TODO section 17)** : un bouton _Filtrer par catégorie_ (icône étiquette, en couleur d'accent quand un filtre est actif) est ajouté à la liste des courriels (à côté des filtres rapides), à la liste des tâches, à la liste des contacts et à la barre d'outils du calendrier (liste et grilles Jour / Semaine / Mois). Son menu propose une entrée cochable par catégorie du registre (logique « ou » : un élément reste affiché s'il porte au moins une des catégories cochées), l'entrée _Sans catégorie_ et _Effacer le filtre_. Le filtre se combine avec la recherche et les filtres rapides existants ; il vaut pour la session en cours (non mémorisé). La logique de filtrage (`CategoryFilter`, `MatchesCategoryFilter`) est dans `winui/app/Categories.h` et couverte par `tests/unit/test_categories.cpp`.

## [0.9.7] — 2026-11-04

### Ajouté

- **Quickwin — Autosave et sauvegarde manuelle des brouillons (TODO section 7, QUICKWINS)** : minuterie d'enregistrement automatique périodique (toutes les 60 secondes) dans `ComposeWindow` sans interruption de la saisie utilisateur, complétée par un bouton « Enregistrer » et le raccourci `Ctrl+S` dans la barre d'outils ; persistance et écrasement propre du brouillon dans le dossier Brouillons du compte expéditeur via la fonction moteur `evo_core_save_draft`, horodatage discret dans la barre de titre (« Brouillon enregistré à HH:mm ») et test de contrat de données JSON validé dans `test_evo_core_contracts.c`.

- **Quickwin — Affichage du quota et espace de stockage (TODO section 3, QUICKWINS)** : nouvelle commande « Espace disque » dans le ruban Fichier pour afficher la jauge de remplissage du compte de messagerie (taux d'occupation, espace utilisé et total via `camel_folder_get_quota_info_sync`), avec outil de nettoyage rapide pour vider la corbeille du compte.

- **Quickwin — Taille du texte de lecture (TODO section 19)** : le choix _Petite / Normale / Grande / Très grande_ de Paramètres › Apparence était enregistré sans effet ; il règle maintenant le zoom du lecteur (85 / 100 / 125 / 150 %), ajustable ensuite par `Ctrl++` / `Ctrl+-`.

- **Quickwin — Ajout de calendriers (TODO section 14)** : bouton « + » dans le volet des calendriers ouvrant une boîte de dialogue (nom + adresse). Adresse vide : calendrier local ; adresse `http(s)://` ou `webcal://` : abonnement iCalendar (backend EDS `webcal`, actualisé toutes les 30 minutes). Nouvelle fonction `evo_core_create_calendar` dans `evo-core`, nouveau calendrier affiché immédiatement. Test de non-régression ajouté dans `test_evo_core_contracts.c`.

- **Quickwin — Bouton d'annulation sur la barre de progression (TODO section 4, QUICKWINS)** : bouton d'arrêt d'urgence intégré dans le panneau de progression de la barre d'état, déclenchant l'annulation immédiate des opérations réseau en cours via l'annulation et la réinitialisation du `GCancellable` dans `evo-core`.

- **Quickwin — Activation / désactivation de compte sans suppression (TODO section 3, QUICKWINS)** : option « Activer ce compte » intégrée dans les propriétés de compte pour activer ou suspendre la synchronisation sans perte de configuration ni suppression, propagation de l'extension `enabled` dans EDS et affichage distinctif « (Désactivé) » dans l'arborescence.

- **Quickwin — Dates, heures et tailles de fichiers localisées (TODO section 20, QUICKWINS)** : centralisation du formatage des tailles de fichiers via l'API système `StrFormatByteSizeW` (respectant la locale Windows de l'utilisateur, ses séparateurs décimaux et ses unités Ko/Mo/Go ou KB/MB/GB), formatage intelligent de la liste des courriels (`FormatSmartDate` avec heure du jour ou date courte selon `DateTimeFormatting`), et suite de tests unitaires dédiée dans `tests/unit/test_helpers.cpp`.

- **Quickwin — Recherche et filtrage instantané dans le Calendrier (TODO section 12, QUICKWINS)** : champ de recherche dédié dans la barre d'outils du calendrier et synchronisation avec la barre globale (Ctrl+E et touche Échap) ; filtrage local en temps réel insensible à la casse et aux accents sur le titre/résumé, le lieu et la description des événements chargés (grilles Jour/Semaine/Mois et vue Liste), avec test unitaire dédié dans `tests/unit/test_helpers.cpp`.

- **Quickwin — Importance haute et basse des messages (TODO section 7, QUICKWINS)** : boutons d'importance haute (!) et basse (↓) ajoutés dans la barre d'outils de `ComposeWindow` avec bascule exclusive, transmission de la propriété `importance` à l'envoi, affichage d'icônes visuelles dans la liste des messages (exclamation rouge pour haute priorité, flèche bleue pour basse priorité) et couverture par tests unitaires dans `tests/unit/test_helpers.cpp`.

- **Quickwin — Affichage en conversations mémorisé par dossier (TODO section 5, QUICKWINS)** : bouton à bascule « Conversations » ajouté dans le ruban Courrier › Affichage, persistance de l'état individuel par dossier sous la clé `conversations.<compte>/<dossier>`, synchronisation automatique lors du changement de dossier et couverture par test unitaire dans `tests/unit/test_settings.cpp`.

- **Quickwin — Temps de travail individuel (Focus) dans le Calendrier (TODO section 13, QUICKWINS)** : commande dédiée dans le ruban Accueil du Calendrier permettant de créer immédiatement un bloc de concentration sans participants avec titre et durée (2h) préremplis.

- **Quickwin — Bascule superposé / côte à côte mémorisée pour le Calendrier (TODO section 12, QUICKWINS)** : bouton à bascule dans le ruban Calendrier › Affichage pour alterner entre la vue globale superposée et la vue côte à côte, avec persistance dans la clé `calendar.layout-mode` et test unitaire dans `tests/unit/test_settings.cpp`.

- **Quickwin — Robustesse de l'installeur MSI et relance post-installation (TODO section 1, QUICKWINS)** : intégration de `MSIRESTARTMANAGERCONTROL=Disable` dans WiX pour éliminer les invites bloquantes de Restart Manager, et configuration de l'action personnalisée `LaunchApplication` conditionnée à la propriété `LAUNCHAPP=1` pour les déploiements silencieux.

- **Quickwin — Exportation complète de dossier au format .eml (TODO section 18, QUICKWINS Top 5)** : nouvelle commande « Exporter tous les messages (.eml)… » dans le menu contextuel par clic droit sur n'importe quel dossier de l'arborescence, permettant d'extraire et sauvegarder en un clic tous ses courriels via un sélecteur de répertoire `FolderPicker`.

- **Quickwin — Courrier indésirable (TODO section 8)** : bouton _Indésirable_ dans le ruban et entrée du menu contextuel des messages ; déplace la sélection vers le dossier Indésirables du compte, ou vers la Boîte de réception si elle s'y trouve déjà.

- **Lot 1 — Encapsulation Job Object et arrêt complet des processus d'arrière-plan (TODO lignes 156-160)** :
  - **Encapsulation Job Object Windows au niveau noyau** : initialisation dès le démarrage (`App::App`) d'un Job Object configuré avec `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE | JOB_OBJECT_LIMIT_SILENT_BREAKAWAY_OK`. Tous les processus satellites et daemons lancés par l'application (`evolution-source-registry.exe`, `evolution-calendar-factory.exe`, `evolution-addressbook-factory.exe`, `gdbus.exe`, `camel-index-control.exe`, `gspawn-win64-helper.exe`) sont automatiquement rattachés au Job Object et terminés instantanément à la fermeture de l'application, y compris en cas d'arrêt forcé.
  - **Arrêt ordonné des services EDS** : destruction propre de `CoreBridge` / `evo-core` sur l'événement `Closed` de la fenêtre principale avant la fermeture de l'interface.
  - **Nettoyage de sécurité résiduel** : balayage des processus de la session (`CreateToolhelp32Snapshot`) à l'extinction pour garantir la fermeture de tout résidu orphelin et libérer tous les verrous de base de données.
  - **Couverture par tests unitaires** : validation du Job Object et de la détection exhaustive des satellites dans `tests/unit/test_helpers.cpp`.

- **Lot 2 — Actions et Confort du Courrier (TODO sections 6, 9 et paramètres)** :
  - **Zoom d'affichage et bascule Texte brut sécurisé / HTML (TODO section 6)** :
    - Raccourcis clavier universels `Ctrl++` (Zoom avant), `Ctrl+-` (Zoom arrière) et `Ctrl+0` (Réinitialisation à 100%) dans le volet de lecture et la fenêtre indépendante (`MessageWindow`).
    - Paliers de zoom précis de 50% à 300% avec persistance automatique dans les préférences (`mail.reading-zoom`).
    - Basculement instantané entre rendu HTML enrichi et texte brut sécurisé (`mail.reading-plain-text`) via bouton dans la barre d'outils du volet de lecture et menu contextuel.
  - **Dialogue et commande « Déplacer / Copier vers le dossier » multi-comptes (TODO ligne 571)** :
    - Boîte de dialogue moderne `ContentDialog` avec champ de recherche en direct (`AutoSuggestBox`) permettant de naviguer et filtrer instantanément l'intégralité des dossiers de tous les comptes configurés (locaux, IMAP, Exchange/M365).
    - Raccourci clavier dédié `Ctrl+Maj+V` et bouton ruban pour déclencher le déplacement ou la copie rapide vers n'importe quel dossier de destination.
  - **Délai personnalisable de marquage automatique comme lu (TODO ligne 899)** :
    - Sélecteur de délai d'attente (1s, 2s, 3s, 5s, 10s, 15s, 30s, 60s) dans *Paramètres > Courrier > Lecture* via la clé `mail.mark-read-delay-seconds`.
    - Prise en compte dynamique dans le `DispatcherTimer` de `MainWindow.MessageList.cpp` lorsque le mode « Après un délai » est sélectionné.
    - Fonctions d'accès typées et conversions fluides `GetInt` / `SetInt` dans `Settings.h` et couverture complète dans `tests/unit/test_settings.cpp`.

## [0.9.6] — 2026-11-03

### Corrigé

- **Pastille de notification de la barre des tâches (Overlay Icon)** :
  - **Élimination des coins noirs et des artefacts graphiques** : remplacement du tracé GDI monochrome par un rendu vectoriel 32-bit ARGB avec transparence alpha native via GDI+ (`SmoothingModeAntiAlias`, `TextRenderingHintAntiAliasGridFit`), éliminant tout artefact noir dans les angles de la pastille.
  - **Adaptation automatique à l'échelle DPI** : calcul dynamique de la taille de l'icône (`GetSystemMetrics(SM_CXSMICON)`) pour s'ajuster parfaitement aux résolutions High-DPI Windows 11 (100%, 125%, 150%, 200%).
  - **Lisibilité et typographie Fluent** : centrage et ajustement proportionnel de la police (« Segoe UI Variable Text » / « Segoe UI ») avec bordure blanche anti-aliasée pour détacher nettement le compteur (ex. « 99+ » ou nombre de courriels non lus) sur l'icône d'Evolution.

### Modifié

- **Unification de la section « À Propos » dans les Paramètres** :
  - **Intégration complète dans Paramètres > À Propos** : transfert de l'ensemble des éléments de l'ancienne fenêtre dédiée (logo grand format, version dynamique, statut et recherche GitHub des mises à jour, bandeau InfoBar avec lien de téléchargement, tableau détaillé des composants du moteur et de l'environnement système, bouton de copie pour le support).
  - **Suppression du doublon** : retrait du bouton « i » (À propos) dans le pied de la barre latérale de navigation et suppression de la boîte de dialogue `ShowAboutDialogAsync`.
  - **Redirection unifiée** : le bouton « À propos » du ruban et l'action « Voir les détails » du dialogue de nouvelle version disponible ouvrent directement la section « Paramètres > À Propos ».

- **Refactoring et homogénéisation de « Paramètres > Courrier > Signatures »** :
  - **Alignement sur le design Fluent des paramètres** : restructuration complète sous forme de cartes standardisées (`CardBackgroundFillColorDefaultBrush`, bordures `CardStrokeColorDefaultBrush`, espacement régulier).
  - **Présentation moderne des signatures** : cartes d'éléments avec icônes graphiques de signature, typographie hiérarchisée et boutons d'action ergonomiques (« Modifier », « Supprimer »).
  - **Carte de positionnement** : intégration du choix de position dans les réponses (« Au-dessus de la citation ») dans une carte standardisée avec icône dédiée.
  - **Cartes d'attribution par compte** : alignement soigné des choix de signatures par compte avec icône de compte et sélecteurs synchronisés.

- **Stabilité au démarrage et élimination définitive du crash post-splashscreen (0x80004002 / 0xc0000005)** :
  - **Correction du gabarit XAML de MessageList et EventList** : suppression des setters `MinHeight` et `Padding` dans `ItemContainerStyle` qui provoquaient une incompatibilité d'interface (`E_NOINTERFACE 0x80004002`) lors de la mesure des conteneurs par le dispatcher XAML.
  - **Protection contre les événements prématurés et la réentrance** : ajout systématique de gardes `if (!m_initialized)` dans les gestionnaires de paramètres (`MainWindow.Settings.cpp`) et de mise en page (`MainWindow.Layout.cpp`) pour neutraliser tout déclenchement d'événement XAML (`Toggled`, `SelectionChanged`) avant la finalisation de l'initialisation de la fenêtre.
  - **Suppression de l'appel anticipé de statut réseau** : élimination de l'appel `UpdateConnectionStatus` dans `SetSplashWindow` avant que la fenêtre ne soit prête, prévenant toute corruption de mémoire sur les conteneurs d'état de compte.
  - **Nettoyage et régénération des binaires intermédiaires** : recompilation propre de l'ensemble des modules assurant un alignement parfait de l'ABI et des structures en mémoire. L'application démarre désormais de manière fluide et pérenne.

### Ajouté

- **Menu et dialogue « Déplacer / Copier vers le dossier » multi-comptes (TODO ligne 571)** :
  - **Prise en charge multi-comptes complète** : intégration dans les menus contextuels des sous-menus pour l'ensemble des comptes configurés, permettant de transférer un message ou une sélection vers un dossier d'un autre compte (ex. IMAP vers Microsoft 365).
  - **Boîte de dialogue complète de sélection (Ctrl+Maj+V)** : dialogue Fluent avec champ de recherche en temps réel (`AutoSuggestBox`), liste interactive de tous les dossiers avec nom de compte et icône de type, support de la validation au double-clic ou par bouton.
  - **Bouton d'action dans le ruban Accueil** : bouton `RibbonMoveButton` avec menu déroulant dynamique et raccourci clavier `Ctrl+Maj+V`.

- **Zoom d'affichage et bascule Texte brut / HTML dans le volet de lecture et MessageWindow (TODO section 6)** :
  - **Paliers de zoom d'affichage et raccourcis universels** : commandes d'agrandissement (`Ctrl++`), réduction (`Ctrl+-`) et réinitialisation (`Ctrl+0`) avec bornes sécurisées (50% à 300%) et mémorisation dans les préférences (`mail.reading-zoom`).
  - **Bascule instantanée Texte brut / HTML** : bouton dédié dans la barre d'outils du volet de lecture et de la fenêtre indépendante permettant de neutraliser tout code HTML et d'afficher le message en texte brut sécurisé formaté (`<pre style="...">`) avec mémorisation (`mail.reading-plain-text`).
  - **Couverture unitaire** : validation des calculs de zoom, des incréments et du formatage dans `tests/unit/test_helpers.cpp`.

- **Exportation par glisser-déposer (Drag & Drop) de courriels vers l'Explorateur Windows et le bureau (TODO lignes 786, 789, 790)** :
  - **Glisser-déposer natif Windows 11 vers l'extérieur** : activation de `CanDragItems` et gestionnaire `DragItemsStarting` sur `MessageList` permettant de glisser un ou plusieurs courriels vers l'Explorateur de fichiers, le bureau ou une autre application.
  - **Prise en charge de la sélection multiple** : glisser plusieurs courriels sélectionnés simultanément pour générer et transférer un lot complet de fichiers `.eml` en une seule manipulation.
  - **Intégration DataPackage et IStorageItem** : association transparente des fichiers `.eml` au `DataPackage` via `SetStorageItems` avec opération `DataPackageOperation::Copy`.
  - **Pré-génération asynchrone et nettoyage automatique** : mise en cache réactive en arrière-plan des fichiers `.eml` lors du changement de sélection (`PrepareDragDropCache`) et purge automatique de `%TEMP%\EvolutionWin\dragdrop\` au démarrage et à la fermeture de l'application via `PurgeDirectoryFiles`.

- **Boîte de dialogue complète des raccourcis clavier et profils Outlook / Evolution (TODO ligne 849)** :
  - **Dialogue dédié et consultation ergonomique** : nouvelle fenêtre d'aide accessible via la touche `F1`, les rubans Fichier (`AppBarButton` avec icône clavier `\xE765`) et la section Paramètres > Général / Apparence.
  - **Recherche interactive en temps réel (AutoSuggestBox)** : filtrage instantané par libellé d'action, catégorie fonctionnelle (Navigation, Courrier, Calendrier, Contacts, Tâches) ou combinaison de touches.
  - **Sélecteur de profils de touches (Outlook / Evolution GNOME)** : affichage dynamique des correspondances de touches selon le profil sélectionné avec persistance dans les préférences (`general.shortcuts-profile`).
  - **Badges typographiques Fluent** : rendu soigné des combinaisons de touches dans des conteneurs arrondis en police monospace haute lisibilité.

- **Activation et désactivation des notifications Windows de nouveau courrier, globalement et par compte / dossier (TODO ligne 826)** :
  - **Gestion par compte dans Paramètres > Notifications** : nouvelle carte interactive permettant de choisir une boîte aux lettres et d'activer/désactiver indépendamment les notifications visuelles (`account.<id>.notifications-enabled`) et le signal sonore (`account.<id>.sound-enabled`).
  - **Menu contextuel dans l'arborescence des dossiers** : option à cocher « Notifications pour ce dossier » et « Notifications pour ce compte » directement accessible par clic droit pour couper le flux d'alertes sur des dossiers volumineux ou secondaires.
  - **Filtrage et métadonnées Toasts** : respect scrupuleux des préférences lors de l'arrivée d'un message (`ShowNewMailNotification`), blocage des Toasts et bips sonores pour les dossiers ou comptes mis en sourdine, et injection des arguments `account` et `folder` dans le Toast pour la navigation au clic.

- **Format de rédaction, police, taille et correcteur orthographique par défaut (TODO ligne 855)** :
  - **Préférences de rédaction enrichie dans Paramètres > Courrier** : nouvelles options Fluent pour choisir la police par défaut (« Segoe UI », « Calibri », « Aptos », « Arial », etc.), la taille de police par défaut (9pt à 18pt), et activer ou désactiver le vérificateur d'orthographe.
  - **Application automatique dans l'éditeur de rédaction** : injection dynamique de la police et de la taille choisies dans le gabarit HTML/CSS de l'éditeur WebView2 (ComposeWindow), configuration de la zone texte brut BodyBox (FontFamily, FontSize), et basculement automatique au format texte brut lors de la création d'un nouveau message si le réglage est configuré.
  - **Activation conditionnelle du correcteur Windows** : le commutateur active ou désactive en temps réel la correction orthographique intégrée (IsSpellCheckEnabled) sur la zone de texte.


- **Visualiseur du flux brut RFC 822 / source MIME intégrale (TODO lignes 473 & 475)** :
  - **Dialogue de diagnostic et inspection technique** : affichage du flux brut non interprété du courriel (en-têtes complets RFC 5322, délimiteurs multi-parties MIME, encodages Base64/Quoted-Printable d'origine) dans une boîte de dialogue dédiée grand format avec police monospace (Cascadia Mono / Consolas).
  - **Recherche textuelle interactive (Ctrl+F)** : barre d'outils supérieure intégrant une recherche dynamique en temps réel avec sélection et défilement automatique sur le motif recherché dans la source.
  - **Boutons d'action rapide** : commande « Copier tout » transférant l'intégralité du flux RFC 822 dans le presse-papiers Windows, et commande « Enregistrer sous (.eml)... » pour exporter le message sur disque via FileSavePicker.
  - **Raccourci clavier universel** : accessible via Ctrl+Maj+U dans le volet de lecture, dans la fenêtre de lecture indépendante MessageWindow, et via le menu contextuel clic-droit de la liste des messages.

- **Menu d'attribution rapide de catégories aux messages sélectionnés (TODO lignes 771 & 773)** :
  - **Menu et raccourci dans le Ruban et le menu contextuel** : intégration du bouton « Catégoriser » dans le ruban Accueil (RibbonCategorizeButton, icône Tag \xE8EC) avec menu déroulant dynamique et raccourci clavier Ctrl+F2, ainsi que sous-menu contextuel dédié lors du clic-droit sur un ou plusieurs courriels.
  - **Palette de catégories standards et synchronisation native** : palette standard de 10 catégories prédéfinies (Rouge, Orange, Jaune, Vert, Bleu, Violet, Important, Travail, Personnel, À suivre) avec pastilles de couleur carrées Fluent et indicateur d'état coché (ToggleMenuFlyoutItem).
  - **Prise en charge moteur et persistance Camel** : extension du traitement des indicateurs dans evo-core pour enregistrer les catégories en tant que drapeaux utilisateur (camel_message_info_set_user_flag) avec synchronisation locale et distante.
  - **Affichage visuel de badges colorés dans la liste des messages** : rendu de badges arrondis aux couleurs de chaque catégorie dans les métadonnées de la ligne de courriel. Option d'effacement complet (« Effacer toutes les catégories ») en un seul clic.

- **Commande « Enregistrer sous (format .eml) » avec sélecteur de fichier FileSavePicker (TODO lignes 453 & 786)** :
  - **Exportation unitaire et par lot native** : intégration de Windows.Storage.Pickers.FileSavePicker avec filtre de fichier .eml et nom par défaut nettoyé (SanitizeFileName) pour le courriel unique, et de FolderPicker lors d'une sélection multiple pour exporter tous les courriels choisis en un seul clic.
  - **Accès direct multi-surfaces** : disponible dans le ruban principal, la barre d'outils du volet de lecture, le menu contextuel clic-droit de la liste des messages, ainsi que la barre d'outils de la fenêtre de lecture dédiée MessageWindow.
  - **Raccourci clavier universel** : assignation du raccourci Ctrl+S (KeyboardAccelerator) dans la fenêtre principale et dans la fenêtre de lecture dédiée pour un enregistrement instantané.

- **Préfixes de réponse et transfert personnalisables et multilingues (TODO ligne 885)** :
  - **Détection multilingue intelligente** : identification des préfixes standards internationaux et régionaux pour éviter la duplication des en-têtes (réponse : `Re:`, `RE:`, `AW:`, `Antw:`, `R:`, `SV:` ; transfert : `TR:`, `Fwd:`, `FW:`, `WG:`, `I:`, `ENC:`).
  - **Options de personnalisation dans Paramètres > Courrier** : sélecteurs Fluent `MailReplyPrefixCombo` (`mail.reply-prefix`) et `MailForwardPrefixCombo` (`mail.forward-prefix`) permettant de choisir les préfixes par défaut.
  - **En-têtes de citation localisés** : adaptation multilingue automatique des en-têtes de citation (texte brut et HTML) selon la langue d'interface active (français, anglais, allemand, italien, espagnol).
  - **Couverture par tests unitaires** : 100% des règles de détection, d'isolation et de persistance validées dans `test_helpers.cpp` et `test_settings.cpp`.

- **Option « Démarrer automatiquement avec Windows » via le Registre utilisateur (TODO ligne 846)** :
  - **Gestion native du Registre HKCU\\...\\Run** : implémentation sécurisée des utilitaires `IsAutoStartupEnabled()` et `SetAutoStartupEnabled()` ciblant `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` sans nécessiter de privilèges administrateur.
  - **Carte de configuration dans Paramètres > Apparence** : interrupteur ergonomique avec icône et libellé explicite mémorisant l'état dans `general.auto-startup` et répercutant immédiatement l'inscription Windows.
  - **Recherche et tests unitaires** : intégration dans le moteur de recherche rapide des réglages et couverture unitaire complète dans `test_helpers.cpp` et `test_settings.cpp`.

- **Commande ruban et option pour afficher / masquer le mini-calendrier latéral (TODO ligne 635)** :
  - **Bouton bascule dans le ruban Calendrier > Affichage** : ajout de la commande « Mini-calendrier » permettant d'afficher ou masquer d'un clic le sélecteur de date mensuel dans le volet latéral gauche.
  - **Option dédiée dans Paramètres > Calendrier** : nouvelle carte avec interrupteur bascule pour configurer la visibilité par défaut (`calendar.show-mini-calendar`).
  - **Synchronisation dynamique et tests unitaires** : synchronisation immédiate entre le ruban, le panneau de configuration et le layout XAML, avec validation unitaire de la clé dans `test_settings.cpp`.

- **Remontée des anomalies de synchronisation calendrier et contacts dans la barre d'état (TODO ligne 345)** :
  - **Détection des erreurs de chargement** : signalement direct dans l'indicateur d'état des connexions en cas d'échec de récupération des événements ou des contacts, avec pastille d'état rouge et message d'explication dans le menu contextuel.
  - **Rétablissement automatique** : réinitialisation transparente du statut de connexion à l'état nominal dès que les données de calendrier ou de contacts sont à nouveau récupérées avec succès.

- **Copie cachée automatique (Cci / Bcc) sur les messages (TODO ligne 239)** :
  - **Champ de réglage dans Paramètres > Courrier** : configuration d'une ou plusieurs adresses en copie invisible automatique (`mail.auto-bcc` et surcharge par compte `account.<id>.auto-bcc`).
  - **Insertion fluide dans ComposeWindow** : préremplissage automatique du champ Cci lors de l'ouverture de la fenêtre de rédaction d'un nouveau message.
  - **Validation par tests unitaires** : persistance et tests de non-régression validés dans `test_settings.cpp`.

- **Demande d'accusé de lecture par défaut et en rédaction (TODO ligne 239)** :
  - **Bouton d'action dans ComposeWindow** : ajout d'un bouton bascule « Accusé de lecture » dans la barre d'outils de rédaction pour activer ou désactiver la demande de confirmation sur chaque message.
  - **Option globale dans Paramètres > Courrier** : réglage `mail.request-read-receipt` et préférence par compte `account.<id>.request-read-receipt` pour solliciter systématiquement un accusé de réception.
  - **Support standard RFC 3798 / 2298 dans evo-core** : émission des en-têtes MIME `Disposition-Notification-To` et `Return-Receipt-To` basés sur l'identité de l'expéditeur lors de l'envoi SMTP.
  - **Validation par tests unitaires** : persistance et tests de non-régression dans `test_settings.cpp`.

- **Option d'activation et durée d'affichage des rappels de calendrier et de tâches (TODO ligne 841)** :
  - **Bascule générale des alertes de rendez-vous** : nouvelle carte dans Paramètres > Notifications permettant d'activer ou de neutraliser l'émission de notifications pour les échéances d'agenda et de tâches (`calendar.reminders-enabled`).
  - **Durée d'affichage configurable** : sélecteur de persistance à l'écran (`calendar.reminders-duration`) proposant 5s, 10s (recommandé), 30s, 1 minute ou persistant jusqu'à action de l'utilisateur.
  - **Indexation de recherche et tests unitaires** : intégration dans le moteur de recherche rapide des paramètres et validation par test unitaire dans `test_settings.cpp`.

- **Choix forcé de la langue dans les Paramètres (TODO ligne 899)** :
  - **Sélecteur de langue personnalisé** : ajout d'une carte dédiée dans Paramètres > Apparence proposant la langue de Windows (par défaut), Français, English, Deutsch, Español et Italiano.
  - **Prise en compte immédiate et au démarrage** : enregistrement de la préférence `general.language` et application via `ApplicationLanguages::PrimaryLanguageOverride` dès le lancement de l'application (`App.xaml.cpp`) et à la sélection.
  - **Information claire utilisateur** : libellé explicatif indiquant que le changement de langue de l'environnement prendra pleinement effet au prochain redémarrage.

- **Filtrage et recherche multicritère par catégorie (TODO ligne 754)** :
  - **Syntaxe de recherche avancée** : prise en charge des sélecteurs cat:<nom> et category:<nom> dans le champ de recherche pour isoler instantanément les messages étiquetés d\'une catégorie.
  - **Indexation des étiquettes dans evo-core** : intégration dynamique des drapeaux utilisateurs (CamelNamedFlags / étiquettes IMAP) dans la routine message_info_matches_query d\'evo-core pour les recherches transversales (dossiers, comptes).
  - **Filtrage local en mémoire** : enrichissement de FilterLocalMessages (MainWindow.MessageFilter.cpp) via l\'algorithme MatchesMessageSearch qui corrèle les champs du message (labels, sujet, expéditeur) en insensibilité à la casse.
  - **Validation par tests unitaires** : ajout d\'une batterie de tests de recherche par catégorie dans 	ests/unit/test_helpers.cpp (43/43 tests validés).

- **Bandeau d\'alerte et gestion des réponses automatiques d\'absence du bureau (TODO ligne 295)** :
  - **Indicateur visible immédiat** : affichage automatique d\'un bandeau persistant InfoBanner (« Réponses automatiques activées pour le compte « X » ») dès la sélection d\'un dossier du compte si les réponses automatiques sont en cours.
  - **Bouton direct « Désactiver »** : bouton d\'action intégré dans le bandeau pour couper instantanément les réponses automatiques sans naviguer dans les réglages.
  - **Avertissement de fin de période** : détection des dates d\'absence dépassées et affichage d\'une notification préventive (« Réponses automatiques expirées ») proposant la désactivation.
  - **Boîte de dialogue de configuration** : ouverture de ShowOutOfOfficeDialogAsync depuis le menu contextuel du compte avec saisie du message personnalisé.
  - **Validation par tests unitaires** : persistance des états et messages d\'absence dans 	ests/unit/test_settings.cpp.

- **Bascule du mode de tri des dossiers depuis le menu contextuel du compte (TODO ligne 533)** :
  - **Menu contextuel enrichi** : ajout d\'un sous-menu « Ordre des dossiers » sur chaque compte dans l\'arborescence (MainWindow.Folders.cpp).
  - **Choix par compte** : bascule directe entre « Dossiers spéciaux d\'abord », « Trier tous les dossiers de A à Z » et « Rétablir l\'ordre global par défaut » avec coches d\'état visuelles (✔).
  - **Priorité de configuration** : prise en compte de la surcharge par compte (ccount.<account>.folder-sort) avec repli fluide sur la préférence globale mail.folder-sort.
  - **Validation par tests unitaires** : vérification de la persistance et de la réinitialisation du tri par compte dans 	ests/unit/test_settings.cpp.

- **Second fuseau horaire dans la grille du calendrier (TODO ligne 605)** :
  - **Affichage bilatéral des créneaux horaires** : intégration dans la gouttière horaire gauche (MainWindow.Calendar.cpp) d\'une double colonne d\'heures (fuseau secondaire et heure locale) avec séparateur visuel discret.
  - **En-têtes clairs des fuseaux** : affichage au sommet de la colonne horaire des abréviations courtes correspondantes (UTC, NYC, LA, PAR, LON, TYO ou libellé personnalisé).
  - **Calculs et conversions automatiques** : algorithmes dédiés (GetTimezoneUtcOffsetHours, GetTimezoneShortLabel, CalculateEquivalentHour, GetLocalUtcOffsetHours) avec prise en compte robuste des décalages et des passages de minuit.
  - **Validation par tests unitaires** : ajout de 3 nouveaux tests complets dans 	ests/unit/test_helpers.cpp (40/40 tests validés).

- **Aperçu du message sous l\'objet et masquage confidentiel des extraits (TODO lignes 398 et 843)** :
  - **Extraction native du texte** : exposition du champ preview (extrait du corps via camel_message_info_get_preview) dans les listes de messages et les recherches transversales evo-core.
  - **Affichage configurable** : sélection de 0 (désactivé), 1, 2 ou 3 lignes d\'extrait sous l\'objet du message dans *Paramètres › Courrier › Lecture et affichage* (mail.snippet-lines).
  - **Mode confidentialité instantané** : prise en compte directe de l\'interrupteur privacy.hide-snippets pour masquer tous les extraits et préserver la discrétion à l\'écran.
  - **Mise à jour visuelle en direct** : rafraîchissement immédiat de la liste de messages lors de la modification des réglages sans rechargement lourd.
  - **Validation par tests unitaires** : couverture des préférences mail.snippet-lines et privacy.hide-snippets dans 	ests/unit/test_settings.cpp.

- **Relève automatique du courrier au démarrage de l'application (TODO ligne 829)** :
  - **Exécution au lancement** : synchronisation immédiate de tous les dossiers de tous les comptes dès la fin de l'initialisation des comptes (`mail.sync-on-startup`).
  - **Contrôle utilisateur** : case à cocher active dans *Paramètres › Courrier* pour activer ou désactiver cette relève initiale.
  - **Validation par tests unitaires** : persistance de `mail.sync-on-startup` vérifiée dans `tests/unit/test_settings.cpp`.

- **Signaux sonores de notification paramétrables (TODO ligne 816)** :
  - **Choix du signal sonore** : sélection entre le son système Windows officiel de nouveau courrier (`MailBeep` / `PlaySoundW`), un carillon discret (`chime`) ou aucun son.
  - **Bouton d'écoute directe** : commande « Tester » dans *Paramètres › Notifications* pour écouter immédiatement le son sélectionné.
  - **Émission asynchrone native** : intégration dans la routine d'arrivée de nouveaux messages `ShowNewMailNotification` sans blocage de l'interface utilisateur.
  - **Validation par tests unitaires** : persistance de `notifications.sound-kind` dans `tests/unit/test_settings.cpp`.

- **Effacement réel des caches WebView2 et aperçus temporaires (TODO ligne 845)** :
  - **Purge complète des caches de rendu** : appel direct à `ClearBrowsingDataAsync` sur le profil WebView2 du lecteur de messages.
  - **Suppression des fichiers temporaires d'aperçus** : nettoyage intégral et sécurisé du répertoire `%TEMP%\EvolutionWin\Previews` via `PurgeDirectoryFiles`.
  - **Bilan d'espace libéré** : calcul dynamique de la taille récupérée et notification informative à l'utilisateur (« Caches vidés : X Ko/Mo libérés »).
  - **Validation par tests unitaires** : suite de tests `PurgeDirectoryFiles` ajoutée dans `tests/unit/test_helpers.cpp` (37/37 tests validés).

- **Calendrier et carnet d'adresses par défaut pour les nouveaux éléments (TODO ligne 271)** :
  - **Sélecteur de calendrier par défaut** : ajout d'une option `calendar.active` dans *Paramètres › Calendrier* pour désigner l'agenda d'enregistrement par défaut des nouveaux rendez-vous et réunions parmi les sources configurées.
  - **Sélecteur de carnet d'adresses par défaut** : ajout d'une option `contacts.active` dans *Paramètres › Contacts* pour choisir le carnet principal d'ajout des nouveaux contacts.
  - **Synchronisation dynamique avec l'interface** : mise à jour instantanée des bandeaux d'indication et des panneaux de sources lors d'une modification des réglages.
  - **Validation par tests unitaires** : ajout des assertions de persistance dans `tests/unit/test_settings.cpp`.

- **Fermer tous les éléments ouverts (TODO ligne 188)** :
  - **Gestion unifiée des fenêtres secondaires** : recensement dynamique et suivi du cycle de vie de toutes les fenêtres de lecture indépendante (`MessageWindow`) et de rédaction de messages (`ComposeWindow`).
  - **Commande dédiée dans le ruban** : bouton `Fermer les fenêtres ouvertes` avec icône dans le ruban Affichage (Courrier et Calendrier) pour refermer instantanément toutes les fenêtres secondaires et ne conserver que la fenêtre principale.
  - **Fermeture propre à l'arrêt** : intégration dans l'événement `Closed` de `MainWindow` pour garantir l'arrêt sans blocage ni fuite de processus en arrière-plan.

- **Ordre des comptes et tri des dossiers dans le volet latéral (Quickwin §1 / §6 / TODO ligne 534)** :
  - **Priorité au compte principal** : le compte de messagerie par défaut est automatiquement positionné en tête de liste dans l'arborescence des dossiers, suivi des autres comptes distants par ordre alphabétique, et enfin des dossiers locaux (« Sur cet ordinateur »).
  - **Tri paramétrable des dossiers** : option permettant de choisir entre l'affichage des dossiers spéciaux en premier (`special-first`, Boîte de réception, Brouillons, Éléments envoyés...) et le tri alphabétique complet de A à Z (`alphabetical`).
  - **Réglage dédié dans les paramètres** : sélecteur direct `mail.folder-sort` dans *Paramètres › Courrier* avec actualisation dynamique de l'arborescence.
  - **Validation par tests unitaires** : tests de persistance de `mail.folder-sort` dans `tests/unit/test_settings.cpp`.

- **Volet des dossiers réductible en Mail et Calendrier (Quickwin §1 / §2 / TODO ligne 181)** :
  - **Trois modes d'affichage ergonomiques** : Normal (pleine largeur dépliée mémorisée), Réduit (bande compacte de 48px pour les icônes de dossiers ou affichage exclusif du mini-calendrier) et Désactivé (volet entièrement masqué à 0px pour maximiser l'espace d'affichage).
  - **Menu déroulant dans le ruban** : bouton `Volet des dossiers` avec options radio (Normal, Réduit, Désactivé) accessible aussi bien dans le ruban Courrier que dans le ruban Calendrier.
  - **Option dédiée dans les paramètres** : sélecteur direct `layout.folder-pane` dans *Paramètres › Apparence* synchronisé avec l'interface.
  - **Validation par tests unitaires** : couverture des transitions d'états dans `tests/unit/test_settings.cpp`.

- **Échelle de temps du calendrier (Quickwin §4 / §12 / TODO ligne 603)** :
  - **Intervalles configurables** : sélection rapide du pas horaire dans la grille Jour / Semaine de travail / Semaine (60 minutes, 30 minutes ou 15 minutes).
  - **Commande dédiée dans le ruban Calendrier** : menu déroulant `RibbonCalendarTimeScale` avec icône d'horloge pour changer dynamiquement l'échelle d'affichage sans quitter la vue active.
  - **Configuration dans les paramètres** : synchronisation bidirectionnelle avec la préférence `calendar.time-scale` dans les paramètres d'affichage du calendrier.
  - **Calcul dynamique de la hauteur des créneaux** : fonction d'assistance `GetCalendarHourHeight` calculant la hauteur optimale de chaque créneau horaire (48px pour 60 min, 72px pour 30 min, 120px pour 15 min) et garantissant la lisibilité des événements courts.
  - **Validation par tests unitaires** : ajout de la suite `CalendarHourHeight` dans `tests/unit/test_helpers.cpp` (36/36 tests validés).

- **Recherche rapide de contacts et accès direct au carnet d'adresses (Quickwin §4 / §14)** :
  - **Champ dédié dans le ruban Accueil** : intégration d'une `AutoSuggestBox` dans le ruban principal de la messagerie (style Outlook) permettant de rechercher n'importe quel contact instantanément.
  - **Suggestions dynamiques en direct** : affichage en temps réel des correspondances avec nom complet et adresse électronique au fur et à mesure de la saisie via `ListBookContacts`.
  - **Navigation fluide vers le carnet d'adresses** : la validation ou la sélection d'un contact bascule automatiquement vers le module Contacts avec le filtre appliqué (`ContactSearchBox`).
  - **Bouton d'accès direct « Carnet d'adresses »** : commande dédiée dans le ruban pour ouvrir immédiatement le carnet d'adresses complet d'un simple clic.
  - **Validation par tests unitaires** : ajout de la suite `FormatContactSuggestion` dans `tests/unit/test_helpers.cpp` (33/33 tests validés).

- **Aperçus sécurisés de pièces jointes simples (Quickwin §2 / §8)** :
  - **Aperçu intégré dans le volet de lecture et la fenêtre de message** : clic direct sur le bouton de n'importe quelle pièce jointe pour basculer instantanément vers un panneau d'aperçu dédié avec bouton « Retour au message », nom du document et boutons d'action (« Enregistrer sous... », « Ouvrir »).
  - **Images supportées** : décodage natif et sécurisé via `BitmapImage` (PNG, JPEG, GIF, BMP, WebP, ICO, TIFF) avec adaptation fluide aux dimensions de l'affichage.
  - **Fichiers texte, code et données** : affichage en texte brut sécurisé sans aucune interprétation de code pour les fichiers texte (`.txt`, `.log`, `.csv`, `.tsv`, `.json`, `.xml`, `.ini`, `.conf`, `.md`, `.patch`, `.sql`, code source C/C++/C#/Python/JS/TS).
  - **Protection des types exécutables à risque** : désactivation automatique de l'aperçu et présentation d'une fiche d'avertissement pour les fichiers exécutables ou non reconnus (`.exe`, `.bat`, `.ps1`, archives, etc.).
  - **Menu contextuel enrichi** : clic droit sur chaque pièce jointe offrant le choix direct entre « Aperçu » et « Enregistrer sous... ».
  - **Validation par tests unitaires** : suite de tests `DetectAttachmentPreviewKind` ajoutée dans `tests/unit/test_helpers.cpp` (29/29 tests validés).

- **Lecture à voix haute du message (`Windows.Media.SpeechSynthesis`) (Quickwin §3 / §18)** :
  - **Synthèse vocale native Windows** : intégration de l'API moderne `Windows.Media.SpeechSynthesis` et `Windows.Media.Playback.MediaPlayer` pour lire le contenu des courriels à voix haute avec les voix système installées sous Windows 11.
  - **Commandes dédiées** : bouton « Lire à voix haute » avec glyphe officiel Fluent (`\xEC92`) dans la barre d'outils du volet de lecture principal et de la fenêtre indépendante (`MessageWindow`), basculant dynamiquement vers un bouton d'arrêt/pause (`\xE71A`) pendant l'écoute.
  - **Extraction et nettoyage de contenu** : utilitaire `ExtractPlainTextForSpeech` extrayant l'en-tête (expéditeur, objet) et nettoyant les balises HTML et entités encodées pour une élocution naturelle et fluide.
  - **Tests unitaires de validation** : tests unitaires d'extraction de texte et de nettoyage HTML ajoutés à `tests/unit/test_helpers.cpp` (26/26 tests réussis).

- **Intégration Windows 11 : Progression et badge sur la barre des tâches (`ITaskbarList3`) (Quickwin §3 / §11)** :
  - **Jauges de progression dynamiques** : affichage de la progression sur l'icône de la barre des tâches lors des synchronisations de boîte ou opérations d'arrière-plan (vert pour déterminé/indéterminé, rouge temporaire en cas d'erreur réseau ou d'envoi).
  - **Badge de courriels non lus (overlay icon)** : génération dynamique d'une icône de superposition 16x16 représentant une pastille bleue Fluent avec le nombre exact de messages non lus (ou `99+`), mis à jour instantanément avec le badge du volet de navigation.
  - **Respect des préférences utilisateur** : prise en compte de la clé `notifications.taskbar-badge` (`true` par défaut), validée par test unitaire dans `tests/unit/test_settings.cpp`.

- **Bouton « Afficher dans le navigateur » (Quickwin §2 / §7)** :
  - **Ouverture native et ergonomique** : ajout d'un bouton dédié avec icône globe (`\xE774`) dans la barre d'outils du volet de lecture (`ReaderPane`), dans la fenêtre indépendante (`MessageWindow`) et dans le menu contextuel par clic droit sur un message.
  - **Rendu HTML autonome et soigné** : routine `BuildStandaloneHtmlMessage` générant un document HTML 5 complet et stylisé (en-tête avec expéditeur, destinataires, date et objet, corps HTML ou texte brut formaté) enregistré dans un emplacement temporaire sécurisé (`%TEMP%\EvolutionWin`).
  - **Lancement dans le navigateur par défaut** : ouverture immédiate via `ShellExecuteW` dans le navigateur Web système (Edge, Chrome, Firefox, etc.) facilitant la consultation des newsletters complexes et courriels transactionnels.
  - **Tests unitaires de validation** : validation de la génération autonome et de l'échappement sécurisé (`test_build_standalone_html_message`) dans `tests/unit/test_helpers.cpp` (24/24 tests réussis).

- **Confirmations de sécurité pour la rédaction et la suppression (Quickwin §5 / §19)** :
  - **Avertissement de pièce jointe oubliée** : analyse syntaxique du sujet et du corps du message dans `ComposeWindow` via `HasAttachmentKeywords` (mots-clés français et anglais comme "pièce jointe", "ci-joint", "en pj", "attachment"). Si aucun fichier n'est joint, une boîte modale Fluent avertit l'expéditeur avant le départ du message.
  - **Avertissement d'envoi sans objet** : confirmation modale automatique si l'objet est vide et que `mail.warn-empty-subject` est actif (activé par défaut).
  - **Confirmation avant suppression définitive (Maj+Suppr et Corbeille)** : interception du raccourci clavier `Suppr` et de la combinaison `Maj+Suppr` sur la liste des messages. Si la suppression est définitive ou effectuée depuis la Corbeille, un dialogue de sécurité `ConfirmAndDeleteMessages()` empêche toute perte accidentelle tant que `mail.confirm-permanent-delete` est actif.
  - **Test unitaire dédié** : ajout du test `test_attachment_keywords` dans `tests/unit/test_helpers.cpp` (22/22 tests réussis).

- **Vider automatiquement la Corbeille à la fermeture (Quickwin §5 / §19)** :
  - **Optionnel via case à cocher dans les Paramètres** : ajout d'une case à cocher standard (`CheckBox` x:Name `MailEmptyTrashOnExitCheck`) dans *Paramètres › Courrier* reliée à la préférence `mail.empty-trash-on-exit` (`false` par défaut).
  - **Purge complète multi-comptes** : lors de la fermeture de la fenêtre principale, si la case est cochée, `EmptyAllTrashFolders()` parcourt l'ensemble des comptes et des dossiers spéciaux pour envoyer la commande de purge définitive `empty` à `evo-core`.
  - **Déduplication sécurisée** : utilisation d'un registre d'UIDs pour éviter tout double déclenchement sur les dossiers mappés.
  - **Validation par test unitaire** : couverture de la clé de configuration et de son repli sécurisé (`false` par défaut) dans `tests/unit/test_settings.cpp`.

- **Gestion complète du statut « Lu / Non lu » (Quickwin §5 / §19)** :
  - **Quatre modes de marquage paramétrables** : configuration via *Paramètres › Courrier* avec prise en charge complète des options *Immédiatement*, *Après 5 secondes*, *Au changement de sélection* et *Manuellement seulement* (`mail.mark-as-read`).
  - **Minuterie asynchrone non-bloquante** : implémentation d'un `DispatcherTimer` dédié pour le mode différé (5 secondes) avec annulation automatique si l'utilisateur change de sélection ou vide la liste avant la fin du délai.
  - **Prise en charge du mode au changement de sélection** : marquage automatique du message précédemment consulté dès qu'un nouveau message est sélectionné ou que le volet de lecture est libéré.
  - **Synchronisation dynamique de l'indicateur serveur** : transmission réelle de l'indicateur `seen` vers `evo-core` et le serveur IMAP/Exchange distant via `SetMessageFlag`.
  - **Validation par test unitaire dédié** : ajout du test `test_settings_mail_read_and_security_options` dans la suite unitaire `tests/unit/test_settings.cpp`.

- **Sélection du module actif au démarrage (Quickwin §5 / §19)** :
  - **Prise en compte automatique à l'ouverture** : application au lancement du réglage `appearance.startup-view` défini dans *Paramètres › Apparence* (Courrier, Calendrier, Contacts ou Tâches).
  - **Transition fluide** : sélection directe du module cible via `SelectNavigationModule` et masquage immédiat des autres vues sans clignotement à l'affichage.
- **Atteindre une date dans le Calendrier (Ctrl+G - Quickwin §4 / §12)** :
  - **Boîte de dialogue modale Windows 11 Fluent** : accessible via le raccourci clavier global Ctrl+G, le ruban Calendrier (*Atteindre la date*) ou le bouton rapide « Aller au… » au-dessus de la grille des rendez-vous.
  - **Sélecteur de date graphique (CalendarDatePicker)** : prépositionné sur la date actuellement visualisée pour une navigation rapide vers n'importe quelle date passée ou future.
  - **Raccourcis en un clic** : boutons « Aujourd'hui » et « +7 jours » intégrés dans la boîte de dialogue pour une navigation ultra rapide.
  - **Bascule automatique de module** : si la commande est appelée depuis Courrier, Contacts ou Tâches, l'application bascule automatiquement vers le Calendrier et se positionne directement sur la date choisie.
- **Raccourcis de navigation globale et vues du calendrier (Quickwin §4 / §12)** :
  - **Navigation instantanée entre modules (Ctrl+1..4 et Ctrl+Alt+1..4)** : bascule directe depuis n'importe quelle vue vers Courrier (Ctrl+1), Calendrier (Ctrl+2), Contacts (Ctrl+3) et Tâches (Ctrl+4).
  - **Bascule rapide des vues Calendrier (Ctrl+Alt+1..5)** : dans la vue Calendrier, les combinaisons Ctrl+Alt commutent instantanément l'affichage entre Jour (Ctrl+Alt+1), Semaine de travail (Ctrl+Alt+2), Semaine (Ctrl+Alt+3), Mois (Ctrl+Alt+4) et Liste (Ctrl+Alt+5).
  - **Infobulles enrichies** : affichage explicite des raccourcis clavier dans les infobulles des modules de navigation (NavigationView) et des boutons de vue du ruban Calendrier.
- **Mode compact des listes (Quickwin #3)** :
  - **Espacement plus étroit pour afficher plus d'éléments** : réduction de la hauteur minimale des lignes (ListViewItem à 30px au lieu de 44px) et des marges intérieures (Padding à 2px au lieu de 8px) dans la liste des messages (MessageList) et la liste des événements du calendrier (EventList).
  - **Bouton à bascule dans le ruban** : ajout du bouton « Mode compact » (RibbonMailCompactDensityToggle et RibbonCalendarCompactDensityToggle) dans l'onglet *Affichage* du ruban Courrier et du ruban Calendrier.
  - **Intégration dans les Paramètres Windows 11 Fluent** : ajout d'une carte de réglage dédiée dans *Paramètres › Apparence* avec interrupteur à bascule synchronisé en direct.
  - **Persistance et mise à jour en direct** : mémorisation dans settings.json (layout.compact-density), application automatique au démarrage et rafraîchissement immédiat de la vue active lors du basculement.
- **Transférer en pièce jointe pour un message seul (Quickwin #2)** :
  - **Action dédiée « Transférer en PJ »** : ajout de boutons dédiés avec icône trombone dans le ruban Courrier (*Accueil*), dans la barre d'outils du volet de lecture (ReaderPane) et dans la fenêtre indépendante (MessageWindow), associés au raccourci clavier Ctrl+Maj+F.
  - **Distinction claire entre transfert dans le corps et transfert en PJ** : le bouton « Transférer » (Ctrl+F) effectue désormais un transfert classique dans le corps du texte (inline avec historique et citations TR:) pour un message unique, tandis que « Transférer en PJ » exporte le message au format standard .eml et le joint à un nouveau courriel.
  - **Menu contextuel enrichi** : présence systématique des actions « Transférer » (dans le corps) et « Transférer en pièce jointe (.eml) » par clic droit dans la liste des messages, que ce soit pour un courriel unique ou pour une sélection multiple.
  - **Prise en charge complète dans MessageWindow** : intégration de l'exportation EML via CoreBridge et ouverture de la fenêtre de rédaction ComposeWindow avec la pièce jointe attachée directement depuis une fenêtre de message individuelle.
- **Option « Volet de lecture : Désactivé » (Quickwin #1)** :
  - **Désactivation complète du volet de lecture** : accessible depuis le menu *Affichage › Volet de lecture* (options *À droite*, *En bas*, *Désactivé*), avec mémorisation dans `settings.json` (`layout.reading-pane`).
  - **Extension pleine largeur de la liste de messages** : lorsque le volet est désactivé, la liste s'étend sur toute la largeur disponible (colonnes 2 à 4) pour un confort de lecture optimal des listes denses.
  - **Ouverture native des messages** : maintien de la sélection active pour les actions du ruban (Répondre, Transférer, Supprimer, etc.) et ouverture des messages en fenêtre indépendante (`MessageWindow`) au double-clic ou avec la touche Entrée.
  - **Optimisation des performances de compilation** : régulation des processus concurrents de compilation (`-m:4` dans `tools\build-winui-app.bat`) évitant la saturation de pagination mémoire lors des builds parallèles.
- **Recherche complète dans les tâches (Ctrl+E et recherche locale)** :
  - **Recherche unifiée dans la barre de titre** : placeholder contextuel « Rechercher dans les tâches (Ctrl+E) » lors de l'affichage de la vue Tâches, avec masquage automatique du sélecteur de portée de dossiers de courriels.
  - **Champ de recherche dédié dans la vue Tâches (`TaskSearchBox`)** : situé dans l'en-tête de la vue, synchronisé en temps réel avec le champ de la barre de titre.
  - **Filtrage multicritère instantané** : recherche insensible à la casse dans l'objet, la description, les catégories, le nom de la liste et le compte source de chaque tâche, avec message informatif en cas d'absence de résultat et effacement rapide via la touche Échap.
- **Volet latéral droit des tâches (To-Do bar façon Outlook)** :
  - **Barre des tâches compacte toujours accessible** : disponible dans les vues Courrier, Calendrier et Contacts, permettant de garder ses tâches en vue sans quitter son travail en cours (repli automatique sur les vues Tâches et Paramètres).
  - **Tri optimisé pour la productivité** : classement prioritaire des tâches en retard en tête (mise en évidence en rouge), suivi des tâches du jour, des échéances les plus proches, et des tâches sans date, avec départage par niveau de priorité.
  - **Ligne de tâche compacte et interactive** : case à cocher pour achever la tâche en un clic, intitulé tronqué, échéance relative intelligente (« Aujourd'hui », « Demain », « En retard (X j) »), indicateur de priorité haute et compte de rattachement. Clic sur une tâche pour ouvrir l'éditeur complet.
  - **Ajout rapide de tâche au clavier** : champ de saisie directe en haut de volet permettant de créer instantanément une tâche par simple appui sur la touche Entrée.
  - **Gestion de la disposition et raccourci clavier** : affichage/masquage via le ruban *Affichage* (*Volet des tâches*) dans Courrier, Calendrier et Contacts, raccourci clavier universel `Alt+F2`, séparateur redimensionnable à la souris (`PaneSplitter`), et persistance automatique de la largeur et de l'état de visibilité dans `settings.json`.
- **Affichage du compte source dans la vue Tâches** :
  - **Badge de compte dédié pour chaque tâche** : affichage pour chaque tâche d'un badge Fluent avec icône, nom du compte source et adresse email associée (ou mention « Sur cet ordinateur » si compte local).
  - **Résolution hiérarchique du compte** : intégration dans `evo-core` (`task_item_new` et `core_list_sources`) des métadonnées `account_name`, `account_email` et `account_uid`, complétée par une résolution WinUI transversale (`GetTaskAccountInfo`) croisant `m_task_lists` et `m_accounts`.
  - **Affichage du compte dans l'éditeur de tâche** : indication contextuelle du compte et de son adresse email sous le choix de la liste de tâches.
- **Action « Créer une tâche » depuis un courriel ou un événement** :
  - **Création depuis un courriel** : accessible depuis le ruban Courrier (*Créer une tâche*, raccourci `Ctrl+Maj+T`), la barre d'outils du volet de lecture et le menu contextuel par clic droit sur un message. Préremplissage automatique du sujet, de la description structurée (expéditeur, date, objet et extrait du message), de l'échéance par défaut (J+1), de la priorité (Haute si le message est marqué d'un suivi, sinon Normale) et présélection de la liste de tâches du compte du message.
  - **Création depuis un événement du calendrier** : bouton dédié dans la fenêtre de détails de l'événement permettant de générer instantanément une tâche liée avec reprise du titre, du lieu, de la description et de l'échéance synchronisée avec la date de l'événement.
- **Indicateur d'avancement dans la barre des tâches (`ITaskbarList3`)** :
  reflète l'état de synchronisation en arrière-plan directement sur l'icône de
  l'application (progression indéterminée, pourcentage ou rouge en cas d'erreur).
- **Refonte complète de la page Paramètres (style Windows 11 Fluent)** :
  - **Navigation par catégories** : volet latéral dédié à gauche proposant 11 catégories structurées (Comptes, Courrier, Calendrier, Contacts, Tâches, Notifications, Apparence, Confidentialité et sécurité, Mise à jour, Avancé, À propos) avec icônes Fluent adaptatives.
  - **Panneau de cartes de réglages Windows 11 (`SettingsCard`)** : conteneur structuré à droite organisant chaque catégorie en sections thématiques et cartes visuelles épurées (titre, description sans jargon, icône, contrôle interactif aligné à droite).
  - **Fil d'Ariane cliquable** : navigation hiérarchique en haut de page (« Paramètres › [Catégorie] ») facilitant le repérage et le retour rapide.
  - **Recherche rapide en direct (`SettingsSearchBox`)** : barre de recherche intégrée avec auto-complétion instantanée filtrant parmi tous les réglages et ouvrant directement la catégorie concernée.
  - **Enregistrement immédiat dans `settings.json`** : persistance automatique et directe des réglages via `Settings::Instance()` dès modification d'un interrupteur ou d'une liste déroulante.
  - **Bascule dynamique du thème** : application immédiate des modes Clair, Sombre ou Système sur l'ensemble de l'interface (`RequestedTheme`) sans redémarrage.
  - **Raccourci clavier universel `Ctrl+,`** et navigation contextuelle directe vers n'importe quelle catégorie (`SelectSettingsCategory`).
  - **Gestion complète du Calendrier dans les Paramètres** : personnalisation des jours de travail ouvrés (boutons Lun-Dim), plage des heures de bureau (début/fin avec cadrage automatique du défilement de la grille), premier jour de la semaine (Lundi, Dimanche ou Samedi avec répercussion instantanée sur le mini-calendrier et les calculs de période), affichage des numéros de semaine, et sélection du fuseau horaire (principal et second fuseau horaire).
- **Écran de démarrage fluide (`SplashWindow`) et robustesse au démarrage** :
  affichage instantané d'une fenêtre de démarrage épurée au lancement de l'application
  pendant l'initialisation du moteur et des services EDS. Transition fluide vers
  la fenêtre principale dès l'événement `ready` ou dès qu'une action utilisateur
  (mot de passe, certificat TLS, OAuth2) est requise. Sécurisation complète contre
  les événements asynchrones précoces du moteur avant montage de l'interface XAML.
- **Support de Visual Studio 2026 et bascule multi-version** : support natif du
  compilateur MSVC 19.51 et de MSBuild 18.x (Visual Studio 2026 Community) dans
  l'ensemble des scripts de compilation (`tools\env.bat`, `tools\check-prereqs.ps1`,
  `tools\build-winui-app.bat`). Variable d'environnement `VS_VERSION` permettant de
  choisir facilement la version (`2026`, `2022`, ou détection automatique de la
  plus récente).
- **Fenêtre de message indépendante (`MessageWindow`)** : ouverture d'un
  message dans une fenêtre dédiée au double-clic, avec la touche Entrée ou via
  l'action *Ouvrir* du menu contextuel. Prise en charge des actions complètes
  (Répondre, Répondre à tous, Transférer, Supprimer, Déplacer, Lu / Non lu,
  Impression native WebView2, enregistrement des pièces jointes), navigation
  message précédent / suivant, mémorisation des dimensions et de la position,
  marquage comme lu à l'ouverture et reprise automatique des brouillons dans la
  fenêtre de rédaction (`ComposeWindow`).
- **Portée de recherche dans la barre de titre** : sélecteur compact intégré
  à la barre de titre permettant de choisir la portée de la recherche :
  *Dossier courant*, *Sous-dossiers*, *Compte courant* ou *Tous les comptes*.
  Texte d'aide dynamique, recherche récursive en profondeur dans le moteur
  `evo-core` (Camel), et affichage discret du dossier / compte d'origine
  sur chaque message trouvé lors d'une recherche transversale.
- **Démarrage rapide depuis le cache local et reprise de session** : affichage
  immédiat de l'arborescence des dossiers et des compteurs depuis le cache Camel
  local sans bloquer sur le réseau (`CAMEL_STORE_FOLDER_INFO_FAST`). Chargement
  instantané de la liste des messages depuis le résumé local (`CamelFolderSummary`)
  avec rafraîchissement asynchrone en arrière-plan. Restauration automatique
  du dernier compte et dossier consulté (`session.account` / `session.folder`).
- **Barre d'état permanente façon Outlook avec indicateur de progression** :
  barre d'état intégrée en bas de fenêtre affichant l'état du dossier à gauche
  (« Tous les dossiers sont à jour », nombre d'éléments), et une barre de
  progression permanente avec libellé indicatif des opérations réseau en cours
  (événements `"progress"` d'`evo-core`, pourcentage d'avancement et masquage
  automatique après achèvement).
- **Indicateur d'état des connexions et mode hors connexion** :
  pastille d'état dynamique (vert connecté, orange en cours, rouge erreur, gris
  hors connexion) avec menu déroulant détaillant chaque compte. Bouton *Se
  reconnecter* pour relancer un compte en échec sans passer par les Paramètres,
  bouton de réessai global, et bascule manuelle *Travailler hors connexion*
  (`evo_core_set_offline`).
- **File d'attente et Boîte d'envoi (« Outbox »)** : les courriels rédigés et
  envoyés en mode hors connexion (ou lors d'une indisponibilité réseau imprévue)
  sont automatiquement stockés dans le dossier local spécial *Boîte d'envoi*
  (`"local"`, `"Outbox"`). Dès que l'application repasse en ligne, ou lors
  d'une relève (F9 ou vérification manuelle), les messages en attente sont
  automatiquement transmis via leurs serveurs SMTP respectifs, copiés dans
  *Éléments envoyés*, puis purgés de la Boîte d'envoi.
- **Simplification de l'assistant d'ajout de compte** : interface moderne et
  épurée présentant uniquement l'adresse, le nom et le mot de passe (ou le flux
  moderne). Les détails techniques (hôtes, ports, nom d'utilisateur, chiffrement
  TLS/STARTTLS) sont masqués sous un `Expander` replié par défaut, avec vérification
  préalable de connectivité avant création effective de la source EDS.
- **Boîte de dialogue complète de modification de compte** : accessible depuis
  les paramètres (*Modifier*) et par clic droit sur l'arborescence (*Propriétés du
  compte…*). Permet de modifier le nom, l'expéditeur, l'adresse, les serveurs entrants
  et sortants, le mot de passe avec test de connectivité, ainsi que d'assigner
  les rôles de dossiers spéciaux (`CAMEL_FOLDER_TYPE_*` : Envoyés, Brouillons,
  Corbeille, Courrier indésirable, Archives) à partir des dossiers du compte.
- **Connexion Google / Gmail OAuth2 conforme RFC 8252** : authentification Google
  exécutée dans le navigateur par défaut avec redirection sur écouteur local
  loopback (`http://127.0.0.1:<port>`), éliminant l'erreur `disallowed_useragent`
  de WebView2. Prise en charge explicite du repli par « mot de passe d'application »
  avec lien d'aide Google.
- **Validation des portées OAuth2 M365 et Gmail** : intégration des portées
  étendues pour la messagerie, les calendriers et les contacts en ligne.

## [0.9.5] — 2026-11-02

### Ajouté

- **Recherche de mise à jour** dans *À propos* : la version installée est
  comparée à la dernière version publiée sur GitHub (Releases) ; si une
  version plus récente existe, un lien mène à sa page de téléchargement.
  Une notification discrète au démarrage prévient également lorsqu'une
  nouvelle version est disponible.
  Aucune donnée n'est envoyée, seule la page publique de la dernière
  version est lue.

### Modifié

- Code : `MainWindow.xaml.cpp` découpé en un fichier par domaine
  (`MainWindow.<Domaine>.cpp`) ; compilation limitée à 4 processus
  parallèles (chaque `cl.exe` charge le PCH d'environ 1 Go).

## [0.9.4] — 2026-11-01

### Ajouté

- **Arborescence des dossiers** : dossiers spéciaux en premier, dans l'ordre
  d'Outlook (Boîte de réception, Brouillons, Éléments envoyés, Éléments
  supprimés, Archive, Courrier indésirable, Boîte d'envoi), puis les autres
  par ordre alphabétique ; noms des dossiers spéciaux en français quel que
  soit le serveur ; dossiers spéciaux reconnus aussi d'après la
  configuration du compte (serveurs IMAP sans SPECIAL-USE) ; icône au trait
  pour la Boîte de réception.
- **Notifications confidentielles** : « Nouveau message » seulement, sans
  expéditeur ni objet (présentation, partage d'écran) ; bouton du ruban
  *Affichage*, commande de la barre d'accès rapide et interrupteur dans
  *Paramètres › Confidentialité*.
- **Position du volet de lecture** (*Affichage › Volet de lecture*) : à
  droite ou en bas de la liste des messages, choix mémorisé ; *Rétablir la
  disposition* le remet à droite.
- **Archiver** (ruban, volet de lecture, menu contextuel, barre d'accès
  rapide, touche Retour arrière) : vers le dossier Archive du compte, créé
  au premier usage ; **Copier vers** un dossier ; derniers dossiers
  utilisés en tête des menus *Déplacer* / *Copier vers* ; menu *Nouvel
  élément* : Rendez-vous (Réunion à venir).
- **Recherche dans la barre de titre** (Ctrl+E, Échap pour effacer) : dossier
  courant en Courrier, contacts en Contacts ; barre de titre plus haute.
- **Calendrier** : barre de navigation (Aujourd'hui, précédent / suivant,
  plage affichée, période Jour / Semaine / Mois mémorisée) ; volet
  *Calendriers* par compte avec couleur, case à cocher pour afficher ou
  masquer chaque calendrier (seuls les calendriers affichés sont lus) et
  calendrier actif des nouveaux événements ; pastille de couleur du
  calendrier devant chaque événement.
- **Ouvrir un événement** (clic dans la liste) : titre, lieu, début et fin
  (date et heure, journée entière), description modifiables et
  enregistrés sur le serveur, organisateur et participants avec leur
  réponse, suppression ; lecture seule pour un agenda non modifiable.
  Nouvel événement : date de fin et journée entière.
- **Grille du calendrier**, comme Outlook : vues Jour, Semaine de travail
  et Semaine (une colonne par jour, blocs colorés par calendrier, côte à
  côte s'ils se chevauchent, journée entière en haut, ligne de l'heure
  actuelle), vue Mois (six semaines, « +N autres ») et vue Liste ; un clic
  ouvre l'événement. Événements périodiques développés en occurrences.
- **Compte Gmail / Google Workspace** complet : collection Google (courrier
  IMAP / SMTP de Gmail, agendas et contacts découverts par EDS), une seule
  connexion Google sans Client ID à saisir ; jetons du courrier fournis et
  renouvelés par le service OAuth2 Google d'EDS. Agendas Google découverts
  après la connexion : le moteur répond aux demandes d'identification du
  service des comptes (relance de l'authentification avec le jeton OAuth2,
  ou nouvelle connexion si le jeton manque).
- **Contacts** : volet *Carnets d'adresses* par compte (Microsoft 365,
  Gmail, local) avec case à cocher pour afficher ou masquer chaque carnet
  (seuls les carnets affichés sont lus) et carnet actif des nouveaux
  contacts ; carnet qui ne s'ouvre pas signalé dans le journal.
- **Autocomplétion des destinataires** (À, Cc, Cci) dès 2 caractères :
  tous les carnets d'adresses, annuaire de l'organisation (GAL) compris,
  avec le carnet d'origine ; adresses récemment utilisées en tête ;
  flèches et Entrée pour choisir.
- Journaux des services evolution-data-server (`evolution-source-registry`,
  fabriques carnet d'adresses / agenda) dans
  `%LOCALAPPDATA%\EvolutionWin\<service>.log`, pour le diagnostic.

### Corrigé

- Calendrier vide : le service des agendas s'arrêtait en lisant les
  calendriers (libération d'une ressource jamais obtenue sous Windows dans
  Camel) ; avertissement dans le journal pour un calendrier qui ne s'ouvre
  pas.
- Comptes Microsoft 365 / Exchange sur une installation par le MSI : les
  services evolution-data-server cherchaient leurs modules (registre,
  carnets d'adresses, agendas) dans le dossier de compilation au lieu de
  `C:\Program Files\Evolution` ; le nouveau compte n'était jamais
  enregistré (« Compte introuvable »).
- Dossiers d'un compte Microsoft 365 ou Exchange qui disparaissaient après
  la première relève : sous Windows, l'enregistrement de la liste des
  dossiers était pris pour une suppression du fichier, et la liste était
  vidée.
- Ajout d'un compte : attente de son enregistrement par le service des
  comptes (jusqu'à 30 s) avant de le connecter, message d'erreur clair
  sinon ; plus de compte sans nom dans la liste.
- Ajout d'un compte Microsoft 365 professionnel : la connexion échouait
  (« CredWrite: Le relais a reçu des données incorrectes ») car les jetons
  OAuth2 dépassaient la taille maximale d'un identifiant Windows (2 560
  octets) ; les secrets longs sont désormais répartis sur plusieurs
  identifiants du Gestionnaire d'identifiants.
- Une erreur inattendue dans un rappel du moteur ou un gestionnaire
  d'événement n'arrête plus l'application : elle est consignée dans
  `%LOCALAPPDATA%\EvolutionWin\errors.log` (plantage à l'ajout d'un compte
  Microsoft 365 sur une installation neuve).
- `publish-release.bat` : les titres du CHANGELOG (« ### Ajouté »…) sont
  conservés dans le message de l'étiquette Git.

## [0.9.3] — 2026-10-31

### Ajouté

- **Releases GitHub** : chaque version est publiée dans les Releases du
  dépôt (installeur MSI, empreinte `.sha256`, notes de ce journal) par
  `tools\publish-release.bat` ; `dist/` n'est plus versionné.
- **Barre de lecture rapide** à gauche de chaque message (comme Outlook) :
  couleur d'accent pour les non-lus ; un clic bascule lu / non lu sans
  ouvrir ni sélectionner le message, info-bulle au survol.
- **Filtres rapides** au-dessus de la liste : Tous / Non lus / Lus, avec
  indicateur, avec pièces jointes, cette semaine ; combinables entre eux et
  avec la recherche.
- **Menu contextuel des dossiers** (clic droit) : *Marquer tout comme lu* ;
  *Vider le dossier* (vers la Corbeille), *Vider la Corbeille* et *Vider les
  Indésirables* (suppression définitive), avec confirmation.
- **Enregistrer sous** (Ctrl+S) : message au format `.eml` ; **Tout
  enregistrer** dans la barre des pièces jointes (dossier au choix, noms en
  double numérotés).
- **Compte par défaut** : badge « Par défaut » et bouton *Définir par
  défaut* dans Paramètres › Comptes ; les nouveaux messages partent de ce
  compte, les réponses et transferts du compte qui a reçu le message.
- **Panneaux redimensionnables** dans la vue Courrier : séparateurs
  déplaçables entre les dossiers, la liste des messages et le volet de
  lecture (curseur de redimensionnement, double-clic pour la largeur par
  défaut) ; largeurs mémorisées d'une session à l'autre.
- Bandeau **« Contenu externe bloqué »** au-dessus du message lorsque des
  images, styles ou pixels de suivi distants ont été bloqués : *Afficher les
  images pour ce message*, *Toujours faire confiance à l'expéditeur*, *Toujours
  faire confiance au domaine*.
- **Paramètres › Confidentialité** : chargement du contenu externe (jamais /
  expéditeurs et domaines de confiance seulement / toujours) et liste des
  expéditeurs et domaines de confiance.
- Lecteur : chaque message est chargé à une adresse interne unique (plus de
  limite de 2 Mo), redirections automatiques bloquées, pas de Referer.
- **Export des contacts** en vCard 3.0 (un fichier ou un par contact, un
  carnet ou tous) et **des agendas et listes de tâches** en iCalendar avec
  leurs fuseaux horaires (vues Contacts et Calendrier).
- **Module Tâches** (barre latérale) : liste par liste de tâches avec objet,
  échéance (en rouge si en retard), priorité, état, pourcentage et
  catégories ; case « terminée », masquage des tâches terminées, filtres
  Aujourd'hui / En retard / Cette semaine / Sans date, tri par échéance ou
  priorité ; éditeur de tâche ; nouvelle tâche avec Ctrl+Maj+K.
- **Gestion des dossiers** (clic droit dans l'arborescence) : nouveau
  dossier (aussi sur un compte), renommer, déplacer vers, copier vers,
  supprimer le dossier (avec confirmation) ; dossiers spéciaux protégés.
- **Signatures** : éditeur dans les Paramètres (texte ou HTML avec
  mise en forme, liens et images), plusieurs signatures nommées, choix par
  compte pour les nouveaux messages et pour les réponses / transferts,
  position au-dessus ou en dessous du texte cité, sélecteur dans la fenêtre
  de rédaction ; images des signatures envoyées en parties liées (cid:).
- **Barre latérale** : barre d'icônes fixe entre Courrier, Calendrier,
  Contacts et Tâches (sans bouton de dépliage, noms en info-bulle) ; badge des
  messages non lus des boîtes de réception sur Courrier.
- **Bandeau d'information** dans les vues Courrier et Calendrier : avis
  avec bouton d'action, par exemple un compte en attente de connexion
  (fenêtre de mot de passe ou de connexion Microsoft fermée) avec *Saisir le
  mot de passe* / *Se connecter*.
- **Ruban** des vues Courrier et Calendrier (onglets *Fichier*, *Accueil*,
  *Envoi/réception*, *Dossier*, *Affichage*) : enregistrer, imprimer,
  paramètres, quitter ; nouveaux éléments, répondre, transférer, lu / non
  lu, suivi ; relève F5 / F9 / Maj+F9 ; gestion du dossier affiché ;
  filtres, volet des dossiers masquable et disposition par défaut ;
  Calendrier : nouvel événement, exporter, aujourd'hui / 30 prochains jours.
- **Barre d'accès rapide** dans la barre de titre : Envoyer/Recevoir et
  Nouveau message par défaut ; personnalisable (tous les dossiers, répondre,
  supprimer, imprimer, nouvel événement, nouvelle tâche), choix mémorisé.
- **Tri des messages** : ligne « Trier par » au-dessus de la liste et menu
  *Affichage › Trier par* ; date, expéditeur, destinataire, objet (sans
  « Re: » / « TR: »), taille, pièces jointes, indicateur, lu / non lu,
  catégories ; ordre inversable, tri mémorisé pour chaque dossier.
- **Ajout de compte unifié** : bouton *Ajouter un compte* ; à partir de
  l'adresse, détection du type (Microsoft 365 / Outlook.com, Exchange de
  l'entreprise, Gmail, IMAP / SMTP) et des serveurs : fournisseurs connus
  (base ISPDB de Thunderbird embarquée, MPL 2.0), serveurs MX du domaine,
  Autodiscover, autoconfig du domaine et ISPDB en ligne, enregistrements
  SRV ; paramètres proposés à confirmer ou corriger, type modifiable,
  configuration manuelle possible. Nouveau type de compte *Exchange de
  l'entreprise* (EWS, mot de passe).

### Corrigé

- Aperçu vidé (« Sélectionnez un message pour le lire ») juste après la
  suppression d'un message, alors que le message suivant venait de s'y
  afficher : le rechargement de la liste désélectionnait le message ;
  idem en changeant de filtre rapide.
- Plantage au renommage d'un dossier IMAP fermé (evolution-data-server) :
  le dossier est gardé ouvert pendant le renommage.
- Signatures illisibles sous Windows (evolution-data-server tentait de les
  exécuter comme scripts) : fichier lu directement.
- Le compte se repliait dans l'arborescence après une opération sur un
  dossier.

## [0.9.2] — 2026-10-31

### Ajouté

- Icône de l'application (celle d'Evolution) : exécutable, barre de titre,
  barre des tâches, Alt+Tab, raccourci du menu Démarrer et « Applications
  installées ».
- Fichiers `VERSION` et `CHANGELOG.md` ; `build-msi.bat` prend sa version
  dans `VERSION` par défaut.
- Boîte **À propos** (en bas de la barre latérale) : version, licence,
  liens vers le dépôt et ce journal, versions des composants
  (evolution-data-server, evolution-ews, GLib, libsoup, Windows App SDK,
  WebView2, Windows) et bouton « Copier les informations » pour les
  rapports de bug.
- Version de l'exécutable (propriétés du fichier) tirée de `VERSION`, comme
  l'installeur et la boîte À propos.
- **Envoyer/Recevoir tous les dossiers** (F9), avec la progression dans la
  barre d'état, et **Mettre à jour le dossier courant** (Maj+F9) ; menu
  déroulant sur le bouton d'actualisation.

### Corrigé

- Mise à jour ou désinstallation pendant qu'Evolution est ouvert :
  l'installeur ferme EvolutionWin et les services evolution-data-server au
  lieu d'afficher un dialogue « fichiers en cours d'utilisation » (souvent
  caché, d'où l'erreur 1618 si l'installation était relancée).

## [0.9.1] — 2026-10-31

### Corrigé

- Boîte de réception vide au premier lancement (installation neuve ou compte
  tout juste ajouté) : la relève de démarrage ouvrait une seconde instance du
  dossier, que le serveur IMAP ne remplissait pas.
- Connexions simultanées d'un même compte : une relève lancée pendant la
  connexion était ignorée sans erreur ; les connexions sont désormais
  sérialisées.

## [0.9.0] — 2026-10-31

### Ajouté

- Comptes **Microsoft 365 / Exchange Online** par Microsoft Graph
  (evolution-ews compilé avec MSVC) : courrier, agendas et carnets
  d'adresses.
- Connexion OAuth2 dans une fenêtre WebView2 (identifiant d'application et
  tenant facultatifs) ; jetons enregistrés dans le Gestionnaire
  d'identifiants Windows et renouvelés automatiquement ; nouvelle connexion
  proposée si le jeton est révoqué.
- Installeur : connecteurs Microsoft 365 et EWS, traductions d'evolution-ews.

### Modifié

- Suppression d'un compte Microsoft 365 : agendas, carnets d'adresses et
  jeton supprimés avec lui.

## [0.8.0] — 2026-10-31

Première version distribuée sous forme d'installeur.

### Ajouté

- **Installeur MSI** autonome (WiX v5), par machine, déployable
  silencieusement (`msiexec /i … /qn`) : EvolutionWin, services
  evolution-data-server et toutes leurs dépendances, runtime Visual C++
  inclus ; raccourci du menu Démarrer ; vérification du runtime WebView2.
- Client natif **WinUI 3** (`EvolutionWin.exe`) sur le moteur
  d'Evolution (evolution-data-server, Camel), compilé avec MSVC :
  - courrier IMAP / SMTP : dossiers et compteurs de non-lus, liste et
    lecture des messages (WebView2, contenu distant bloqué), relève
    automatique et notifications Windows ;
  - rédaction texte et HTML, réponses, transferts, pièces jointes,
    impression ;
  - actions sur les messages (lu / non lu, drapeau, déplacer, supprimer),
    sélection multiple, recherche (en-têtes et corps) ;
  - calendrier et contacts d'evolution-data-server ;
  - gestion des comptes, mots de passe dans le Gestionnaire d'identifiants
    Windows, dialogue de certificats TLS ;
  - S/MIME et OpenPGP (Gpg4win) à la lecture et à l'envoi.

[0.9.3]: https://github.com/pitch7900/Evolution-WindowsPort/compare/v0.9.2...HEAD
[0.9.2]: https://github.com/pitch7900/Evolution-WindowsPort/compare/v0.9.1...v0.9.2
[0.9.1]: https://github.com/pitch7900/Evolution-WindowsPort/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/pitch7900/Evolution-WindowsPort/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/pitch7900/Evolution-WindowsPort/releases/tag/v0.8.0
