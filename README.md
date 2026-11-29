# SIGNAL — Système d'alerte d'urgence vers la police

Application mobile **Flutter** permettant d'envoyer une alerte à la police en **un geste**, même **sans connexion internet**, via un **SMS** contenant la position GPS et l'identité de l'émetteur.

> Prototype hors ligne. L'alerte part par SMS et la position vient du GPS, sans internet.

---

## Sommaire

- [Concept](#concept)
- [Fonctionnalités](#fonctionnalités)
- [Parcours d'alerte](#parcours-dalerte)
- [Format du SMS](#format-du-sms)
- [Écrans de l'application](#écrans-de-lapplication)
- [Architecture du projet](#architecture-du-projet)
- [Stack technique](#stack-technique)
- [Installation et lancement](#installation-et-lancement)
- [Tests et qualité](#tests-et-qualité)
- [Données de démonstration](#données-de-démonstration)
- [Design system](#design-system)
- [Permissions](#permissions)
- [Limitations du prototype](#limitations-du-prototype)
- [Documentation](#documentation)

---

## Concept

SIGNAL est conçu pour les situations d'urgence où l'utilisateur ne peut pas téléphoner : agression, cambriolage, violence conjugale, accident, etc.

L'application :

1. Capture la **position GPS** de l'utilisateur.
2. Compose un **SMS compact** à destination du **numéro court de la police (117)**.
3. Envoie l'alerte **même hors ligne** (mise en file d'attente, renvoi automatique au retour du réseau).
4. Suit le cycle de vie de l'alerte : envoi → accusé de réception → patrouille en route.
5. Permet d'**annuler** une fausse alerte avec un **code PIN**.

L'application est **bilingue français / malgache** et fonctionne en **mode discret** (appui long, sans compte à rebours ni son).

---

## Fonctionnalités

### Alerte d'urgence
- Gros bouton d'alerte central avec animation.
- **Appui simple** : compte à rebours de **5 secondes** avant envoi (annulable).
- **Appui long** (mode discret) : envoi immédiat, sans compte à rebours.
- Sélection du **type de danger** :
  - Agression (`AGR`, priorité critique)
  - Cambriolage (`CAM`, priorité élevée)
  - Violence conjugale (`VIO`, priorité critique)
  - Accident (`ACC`, priorité normale)
  - Autre (`AUT`, priorité normale)

### Envoi hors ligne
- L'alerte est mise **en file d'attente** si le réseau mobile est indisponible.
- **Renvoi automatique** dès que le réseau est rétabli.
- Bouton **Réessayer** manuel.
- Indicateur d'état réseau et GPS sur l'accueil.

### Suivi de l'alerte
- Cycle de statut : `Envoi en cours` → `En attente` → `Envoyée` → `Reçue` → `Prise en charge` → `Annulée`.
- Fil des **messages SMS** (sortants / entrants).
- Historique des **mises à jour de position** (latitude, longitude, précision).
- **Actualisation de la position** en un geste (nouveau SMS de mise à jour).
- Bouton **Appeler la police (117)**.
- **Annulation sécurisée** par code PIN.

### Historique
- Liste de toutes les alertes triées de la plus récente à la plus ancienne.
- Accès au détail de chaque alerte.
- État vide illustré.

### Preuves (capture discrète)
- Module de capture **audio / vidéo** (caméra + micro) pendant une alerte.
- Écran **déguisé en calculatrice** pour rester discret.
- Arrêt de l'enregistrement par **appui long sur `=`** puis saisie du PIN.
- Stockage privé des fichiers dans l'application.
- Liste des preuves avec ouverture et suppression.
- Préparation des autorisations micro / caméra depuis les réglages.

### Onboarding
- Écran de bienvenue et présentation du concept.
- Vérification du **numéro de téléphone** par code SMS (démo : `1234`).
- Création du **profil** (nom complet, adresse habituelle).
- Possibilité d'explorer la démo directement.

### Réglages
- Profil et modification du code PIN.
- **Contacts de confiance** (5 maximum).
- Changement de **langue** (français / malgache).
- **Mode discret**.
- **Réduire les animations**.
- Simulation du **réseau** (démo).
- Preuve discrète : activation, démarrage automatique, format de capture.
- Réinitialisation complète des données.

### Accessibilité
- Libellés sémantiques sur les actions principales.
- Respect de la préférence système **réduire les animations**.
- Zones tactiles généreuses (cible minimale ~44 px).
- Retour haptique sur les actions critiques.

---

## Parcours d'alerte

```
Utilisateur
   │
   ├─ Appui simple ──► Compte à rebours 5 s ──► Envoi
   │                        │
   │                        └─ Annuler ──► Retour accueil
   │
   └─ Appui long (discret) ──► Envoi immédiat
                                │
                                ▼
                    Capture position GPS
                                │
                                ▼
                    Envoi SMS vers le 117
                       │              │
                    en ligne       hors ligne
                       │              │
                       ▼              ▼
                    Envoyée        En attente
                       │              │
                       ▼              └─ Réseau rétabli ──► Renvoi auto
                 Reçue (accusé)
                       │
                       ▼
              Prise en charge (patrouille)
                       │
                       ▼
             Annulation possible (PIN)
```

---

## Format du SMS

Format compact, tenant dans **un seul SMS (< 160 caractères)** :

```
SIGNAL|<ID>|<TYPE>|<LAT>,<LON>|<HH:MM>|<EMITTER_ID>
```

Exemple :

```
SIGNAL|A2417|AGR|-18.8792,47.5079|14:05|EM-4567
```

| Champ | Description |
|-------|-------------|
| `SIGNAL` | Préfixe identifiant le système |
| `ID` | Référence de l'alerte (sans tiret) |
| `TYPE` | `AGR`, `CAM`, `VIO`, `ACC` ou `AUT` |
| `LAT,LON` | Coordonnées GPS (4 décimales) |
| `HH:MM` | Heure de création |
| `EMITTER_ID` | Identifiant de l'émetteur (4 derniers chiffres du téléphone) |

Le numéro court de la police est défini par la constante `kPoliceShortNumber = '117'` (`lib/services/sms_service.dart`).

---

## Écrans de l'application

| Écran | Fichier | Rôle |
|-------|---------|------|
| Bienvenue | `lib/screens/onboarding/welcome_screen.dart` | Présentation et entrée dans l'app |
| Téléphone | `lib/screens/onboarding/phone_screen.dart` | Vérification du numéro par code SMS |
| Profil | `lib/screens/onboarding/profile_screen.dart` | Nom et adresse de l'utilisateur |
| Accueil | `lib/screens/home_screen.dart` | Bouton d'alerte et choix du danger |
| Compte à rebours | `lib/screens/countdown_screen.dart` | Décompte de 5 s avant envoi |
| Détail d'alerte | `lib/screens/alert_detail_screen.dart` | Suivi, position, messages, annulation |
| Historique | `lib/screens/history_screen.dart` | Toutes les alertes passées |
| Réglages | `lib/screens/settings_screen.dart` | Profil, contacts, préférences, preuves |
| Preuves | `lib/screens/evidence_screen.dart` | Fichiers capturés (ouvrir / supprimer) |
| Calculatrice (déguisement) | `lib/screens/disguised_screen.dart` | Capture discrète audio/vidéo |
| Shell | `lib/screens/home_shell.dart` | Navigation par onglets |

---

## Architecture du projet

```
lib/
├── main.dart                     # Point d'entrée, chargement de l'état
├── app.dart                      # MaterialApp, thème, routage initial
├── l10n/
│   └── strings.dart              # Traductions FR / MG
├── models/
│   ├── alert.dart                # Alerte, statuts, SMS, mises à jour
│   ├── danger_type.dart          # Types de danger, priorités, codes SMS
│   ├── evidence.dart             # Preuves (mode, statut, métadonnées)
│   ├── profile.dart              # Profil utilisateur
│   └── trusted_contact.dart      # Contact de confiance
├── state/
│   └── app_state.dart            # ChangeNotifier global (état + logique)
├── services/
│   ├── location_service.dart     # Service de localisation (démo)
│   ├── sms_service.dart          # Format et envoi du SMS (démo)
│   ├── storage_service.dart      # Persistance SharedPreferences
│   ├── evidence_service.dart     # Capture caméra / audio
│   ├── evidence_files.dart       # Export conditionnel IO / Web
│   ├── evidence_files_io.dart    # Fichiers natifs
│   └── evidence_files_web.dart   # Fichiers Web
├── screens/                      # Écrans de l'application
├── widgets/                      # Composants réutilisables
├── theme/                        # Couleurs, typographie, thème
└── utils/                        # Formatage, routes, couleurs de statut
```

L'état global est géré avec **Provider** (`ChangeNotifierProvider<AppState>`). `AppState` centralise les alertes, le profil, les contacts, les preuves, la langue et les préférences, et persiste le tout via `StorageService`.

---

## Stack technique

- **Flutter** (Dart SDK `^3.14.0`) — Material 3, thème sombre.
- **Provider** — gestion d'état réactive.
- **shared_preferences** — persistance locale (profil, alertes, réglages).
- **google_fonts** — typographies Archivo, IBM Plex Sans, IBM Plex Mono.
- **camera** — capture vidéo.
- **record** — capture audio.
- **path_provider** / **path** — stockage des fichiers de preuve.
- **open_filex** — ouverture des fichiers de preuve.
- **wakelock_plus** — maintien de l'écran allumé pendant la capture.
- **flutter_lints** — règles de lint.

---

## Installation et lancement

### Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install) stable (Dart 3.14+)
- Android Studio / Xcode selon la plateforme cible
- Un émulateur ou un appareil physique

### Étapes

```bash
# 1. Récupérer le dépôt
git clone git@github.com:Kanel0/urgency.git
cd urgency

# 2. Installer les dépendances
flutter pub get

# 3. Vérifier l'environnement
flutter doctor

# 4. Lancer l'application
flutter run
```

### Compilation

```bash
# Android
flutter build apk --release

# iOS (macOS requis)
flutter build ios --release

# Web
flutter build web --release
```

> La capture audio/vidéo et le stockage local sont optimisés pour mobile. Sur Web, certaines fonctions (taille de fichier, accès natif) sont simulées.

---

## Site web de téléchargement

Un site vitrine statique est disponible dans le dossier `website/`. Il présente l'application et permet de télécharger l'APK depuis les **GitHub Releases**.

- Site : <https://kanel0.github.io/urgency/> (une fois GitHub Pages activé)
- Fichier direct : <https://github.com/Kanel0/urgency/releases/latest/download/signal.apk>
- Toutes les versions : <https://github.com/Kanel0/urgency/releases>

### Aperçu local

```bash
cd website
python3 -m http.server 8080
# puis ouvrir http://localhost:8080
```

### Déploiement

- Le workflow `.github/workflows/deploy-pages.yml` publie le dossier `website/` sur **GitHub Pages** à chaque modification.
- Le workflow `.github/workflows/release-apk.yml` construit l'APK et crée une **release GitHub** (asset `signal.apk`) lors du push d'un tag `v*`.

> Activation unique : dans **Settings → Pages**, choisir la source **GitHub Actions**.

---

## Tests et qualité

```bash
# Analyse statique
flutter analyze

# Tests unitaires
flutter test
```

Le test `test/sms_format_test.dart` vérifie :

- le format compact exact du SMS ;
- le code de type selon le danger ;
- la longueur du SMS (< 160 caractères) ;
- le numéro court de la police (`117`).

---

## Données de démonstration

| Élément | Valeur |
|---------|--------|
| Code SMS de vérification | `1234` |
| Code PIN par défaut | `1234` |
| Numéro de la police | `117` |
| Profil de démo | `R. Andriamalala` — `+261 34 12 345 67` |
| Adresse de démo | `Lot II M 45, Ivandry` |
| Identifiant émetteur | `EM-4567` |

> La position et l'envoi de SMS sont **simulés** dans cette version (services de démo).

---

## Design system

Palette sombre inspirée d'un vert profond avec un accent ambré :

| Rôle | Couleur |
|------|---------|
| Fond | `#0E1613` |
| Surface | `#131F1B` |
| Accent | `#F2B33D` |
| Critique | `#FF6B6B` |
| Succès | `#57C99A` |
| Texte | `#E9EFE9` |

Typographies :

- **Archivo** — titres et affichage.
- **IBM Plex Sans** — texte courant.
- **IBM Plex Mono** — données techniques (coordonnées, références).

Le thème et les composants sont définis dans `lib/theme/`.

---

## Permissions

### Android (`android/app/src/main/AndroidManifest.xml`)
- `CAMERA`
- `RECORD_AUDIO`

### iOS (`ios/Runner/Info.plist`)
- `NSCameraUsageDescription`
- `NSMicrophoneUsageDescription`

La localisation est simulée dans cette version ; l'ajout d'un vrai service GPS nécessitera les permissions de localisation correspondantes.

---

## Limitations du prototype

- **Position GPS simulée** (`DemoLocationService` autour d'Antananarivo).
- **Envoi SMS simulé** (`DemoSmsService`) : aucun SMS réel n'est envoyé.
- Les statuts « Reçue » et « Prise en charge » sont simulés par des temporisateurs.
- Le déclenchement de la **capture discrète** depuis l'accueil n'est pas encore raccordé dans cette version, bien que l'écran déguisé et le service de capture existent.
- Aucune authentification serveur : les données restent **locales à l'appareil**.

---

## Documentation

- Référence Flutter : <https://docs.flutter.dev/>
- Dépôt GitHub : <https://github.com/Kanel0/urgency>

---

*Prototype réalisé avec Flutter. SIGNAL — un geste, la police est prévenue.*
