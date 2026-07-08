# Santé Communautaire — Conception technique et code source

Application mobile Flutter, développée selon une architecture inspirée du
modèle **MVC** (Modèle - Vue - Contrôleur), avec stockage local SQLite et
gestion d'état par **Provider**. Ce document décrit l'organisation technique
du projet ; le code correspondant se trouve dans `lib/`.

## Sommaire

1. [Architecture Flutter](#1-architecture-flutter)
2. [Classes métier](#2-classes-métier)
3. [Base de données locale (SQLite / sqflite)](#3-base-de-données-locale-sqlite--sqflite)
4. [Gestion d'état (Provider)](#4-gestion-détat-provider)
5. [Navigation entre les pages](#5-navigation-entre-les-pages)
6. [Packages Flutter utilisés](#6-packages-flutter-utilisés)
7. [Stratégie de tests](#7-stratégie-de-tests)
8. [Stratégie de débogage](#8-stratégie-de-débogage)
9. [Optimisation des performances](#9-optimisation-des-performances)
10. [Déploiement et gestion du code source (GitHub)](#10-déploiement-et-gestion-du-code-source-github)

---

## 1. Architecture Flutter

Le projet applique une adaptation du modèle **MVC** à Flutter, organisée en
quatre couches empilées, chacune ne connaissant que la couche immédiatement
en dessous d'elle :

![Architecture en couches](docs/architecture_couches.png)

| Couche MVC | Dossier | Rôle |
|---|---|---|
| **Modèle** | `lib/models/` | Classes métier pures (aucune dépendance Flutter), représentant les données de l'application. |
| **Modèle (accès aux données)** | `lib/services/` | Logique métier + accès à la base SQLite. Fait le lien entre les modèles et le stockage. |
| **Contrôleur** | `lib/providers/` | `ChangeNotifier` qui orchestrent les appels aux services et exposent un état observable aux vues. |
| **Vue** | `lib/screens/`, `lib/widgets/` | Écrans (`screens/`) et composants réutilisables (`widgets/`). Aucune requête SQL ni règle métier : uniquement de l'affichage et des interactions utilisateur. |

Règle de dépendance stricte : **une vue n'appelle jamais directement un
service** ; elle passe systématiquement par un provider
(`context.watch<XProvider>()` / `context.read<XProvider>()`). Cela permet de
tester la logique métier indépendamment de l'interface (voir section 7).

```
lib/
├── main.dart                 # Point d'entrée : Providers + thème + routeur
├── models/                   # Modèle (classes métier)
│   ├── utilisateur.dart
│   ├── rendez_vous.dart
│   ├── conseil_sante.dart
│   ├── medicament.dart
│   └── centre_sante.dart
├── services/                 # Accès aux données + logique métier
│   ├── database_service.dart # Singleton SQLite (schéma, connexion)
│   ├── rendez_vous_service.dart
│   ├── medicament_service.dart
│   ├── conseil_service.dart
│   ├── centre_service.dart
│   ├── notification_service.dart
│   └── donnees_demo_service.dart
├── providers/                # Contrôleur (gestion d'état)
│   ├── rendez_vous_provider.dart
│   ├── medicament_provider.dart
│   ├── conseil_provider.dart
│   └── centre_provider.dart
├── screens/                  # Vue - écrans
│   ├── accueil_screen.dart
│   ├── rendez_vous_screen.dart
│   ├── nouveau_rendez_vous_screen.dart
│   ├── rendez_vous_detail_screen.dart
│   ├── rappels_screen.dart
│   ├── nouveau_rappel_screen.dart
│   ├── centres_screen.dart
│   ├── centre_detail_screen.dart
│   ├── historique_screen.dart
│   └── conseil_detail_screen.dart
├── widgets/                  # Vue - composants réutilisables
│   ├── app_bottom_nav.dart
│   ├── conseil_card.dart
│   ├── rendez_vous_tile.dart
│   ├── rappel_tile.dart
│   └── centre_tile.dart
├── navigation/
│   └── app_router.dart       # Routes nommées
└── utils/
    └── app_theme.dart        # Couleurs et thème (issus de la Partie 1)
```

## 2. Classes métier

Cinq classes métier, définies dans `lib/models/`, sans aucune dépendance à
Flutter (uniquement du Dart pur) afin de rester facilement testables :

| Classe | Fichier | Attributs principaux |
|---|---|---|
| `Utilisateur` | `utilisateur.dart` | `id`, `nom`, `age`, `sexe`, `localisation`, `role` (patient / agent de santé / famille) |
| `RendezVous` | `rendez_vous.dart` | `id`, `centreSanteId`, `centreNom`, `date`, `motif`, `statut` (à venir / terminé / annulé), `observations` |
| `ConseilSante` | `conseil_sante.dart` | `id`, `titre`, `theme`, `contenu`, `dateAjout` |
| `Medicament` | `medicament.dart` | `id`, `nom`, `dosage`, `heure`, `dateDebut`, `dureeJours`, `prisAujourdHui` |
| `CentreSante` | `centre_sante.dart` | `id`, `nom`, `adresse`, `latitude`, `longitude`, `typeStructure`, `horaires`, `telephone` |

Chaque classe expose :
- un constructeur `const` avec paramètres nommés ;
- `toMap()` / `fromMap()` pour la conversion vers/depuis SQLite ;
- `copyWith()` pour créer des variantes immuables ;
- ses propres règles métier simples (ex : `RendezVous.estPasse`,
  `Medicament.traitementEnCours`, `CentreSante.distanceKm()`).

`RendezVous` sert aussi de support à l'**historique des consultations** :
un rendez-vous au statut `termine` (avec ses `observations`) constitue une
entrée d'historique, ce qui évite de dupliquer une sixième classe pour un
concept très proche.

## 3. Base de données locale (SQLite / sqflite)

Toutes les données personnelles sont stockées sur l'appareil via le package
`sqflite`, conformément au choix de stockage local défini en Partie 1
(fonctionnement hors ligne, rapidité, confidentialité).

`DatabaseService` (`lib/services/database_service.dart`) est un **singleton**
: une seule connexion à la base `sante_communautaire.db` est ouverte pour
toute l'application. Il est la seule classe à exécuter du SQL brut ; tous les
autres services passent par lui.

Schéma (5 tables, une par classe métier) :

```sql
CREATE TABLE utilisateurs (id, nom, age, sexe, localisation, role);
CREATE TABLE centres_sante (id, nom, adresse, latitude, longitude, typeStructure, horaires, telephone);
CREATE TABLE rendez_vous (id, centreSanteId, centreNom, date, motif, statut, observations);
CREATE TABLE medicaments (id, nom, dosage, heure, dateDebut, dureeJours, prisAujourdHui);
CREATE TABLE conseils_sante (id, titre, theme, contenu, dateAjout);
```

Des index (`idx_rdv_date`, `idx_rdv_statut`, `idx_medic_heure`) accélèrent les
tris et filtres les plus fréquents (voir section 9).

Chaque classe métier possède un **service** dédié (`RendezVousService`,
`MedicamentService`, `ConseilService`, `CentreService`) qui encapsule les
requêtes CRUD *et* les règles métier associées (ex :
`RendezVousService.archiverRendezVousDepasses()`).

## 4. Gestion d'état (Provider)

Le projet utilise **Provider** plutôt que Riverpod, pour deux raisons
adaptées au contexte du projet :
- API plus simple à mettre en œuvre pour une équipe qui découvre la gestion
  d'état réactive (`ChangeNotifier` + `notifyListeners()` restent proches du
  modèle objet classique) ;
- intégration native avec `BuildContext` (`context.watch`, `context.read`),
  sans génération de code (contrairement à Riverpod avec `riverpod_generator`).

Quatre providers, un par domaine fonctionnel :

```dart
class RendezVousProvider extends ChangeNotifier {
  List<RendezVous> _aVenir = [];
  bool _enChargement = false;

  Future<void> charger() async {
    _enChargement = true;
    notifyListeners();
    _aVenir = await _service.obtenirAVenir();
    _enChargement = false;
    notifyListeners();       // déclenche la reconstruction des écrans abonnés
  }
}
```

Déclarés une seule fois, au sommet de l'arbre, dans `main.dart` :

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ConseilProvider()),
    ChangeNotifierProvider(create: (_) => RendezVousProvider()),
    ChangeNotifierProvider(create: (_) => MedicamentProvider()),
    ChangeNotifierProvider(create: (_) => CentreProvider()),
  ],
  child: MaterialApp(...),
)
```

## 5. Navigation entre les pages

Navigation par **routes nommées**, centralisées dans
`lib/navigation/app_router.dart` (constantes `AppRoutes.*` +
`AppRouter.genererRoute`), plutôt que des `Navigator.push(MaterialPageRoute)`
dispersés dans chaque écran.

![Schéma de navigation](docs/navigation.png)

- Les 5 écrans principaux sont accessibles depuis la barre de navigation
  basse commune (`AppBottomNav`), qui utilise `pushReplacementNamed` pour
  éviter d'empiler les écrans principaux les uns sur les autres.
- Les écrans de détail (`RendezVousDetailScreen`, `CentreDetailScreen`,
  `ConseilDetailScreen`) reçoivent leurs données via les `arguments` de la
  route, avec un typage explicite (pas de `Map` générique).

## 6. Packages Flutter utilisés

| Package | Usage |
|---|---|
| `provider` | Gestion d'état (contrôleurs de l'architecture MVC). |
| `sqflite` | Base de données locale SQLite. |
| `path` | Construction du chemin du fichier de base de données. |
| `intl` | Formatage des dates en français (`d MMMM yyyy`). |
| `flutter_local_notifications` | Notifications locales pour les rappels de médicaments et de rendez-vous. |
| `flutter_lints` *(dev)* | Règles d'analyse statique du code. |
| `integration_test` *(dev)* | Tests d'intégration de bout en bout. |
| `sqflite_common_ffi` *(dev)* | Exécution de SQLite en pur Dart pour les tests unitaires (sans émulateur). |

## 7. Stratégie de tests

Trois niveaux de tests, dans `test/` et `integration_test/` :

### Tests unitaires (`test/unit/`)
Vérifient la logique métier **sans Flutter ni base de données réelle** :
- `medicament_test.dart` : calcul de `dateFin`, `traitementEnCours`,
  sérialisation `toMap`/`fromMap`.
- `centre_et_rendez_vous_test.dart` : calcul de distance (Haversine),
  `estPasse`, libellés de statut.
- `rendez_vous_service_test.dart` : le service complet (création,
  annulation, passage à l'historique), en s'appuyant sur `sqflite_common_ffi`
  pour simuler SQLite en mémoire, sans appareil ni émulateur.

### Tests de widgets (`test/widget/`)
Vérifient l'affichage et les interactions d'un widget isolé, via
`WidgetTester` :
- `conseil_card_test.dart` : le titre et le thème s'affichent, le `onTap`
  est bien déclenché.
- `rappel_tile_test.dart` : le clic sur la case à cocher déclenche
  `onChangerPris` avec la bonne valeur.

### Tests d'intégration (`integration_test/`)
Valident un **parcours utilisateur complet**, sur un appareil ou émulateur
réel :
- `parcours_rendez_vous_test.dart` : ouverture de l'app → onglet RDV →
  création d'un rendez-vous → vérification qu'il apparaît dans la liste.

### Exécution

```bash
flutter test                                   # tests unitaires + widgets
flutter test integration_test                  # tests d'intégration (émulateur requis)
flutter test --coverage                        # avec rapport de couverture
```

## 8. Stratégie de débogage

- **Flutter DevTools** : inspection de l'arbre de widgets (repérer les
  reconstructions inutiles avec l'onglet *Performance* et l'option *Track
  widget rebuilds*), inspection de la base SQLite via l'onglet *App Size* /
  extension *Database inspector*, et profilage mémoire pour détecter les
  fuites (ex : `AnimationController` non disposé).
- **Logs structurés** : usage de `debugPrint()` (plutôt que `print()`, tronqué
  automatiquement pour éviter de saturer la console) dans les services, avec
  un préfixe par domaine (`[RendezVousService]`, `[MedicamentService]`) pour
  filtrer facilement dans DevTools ou `flutter logs`.
- **Breakpoints conditionnels** : posés dans les `providers/` (points de
  passage obligés entre UI et données) pour observer l'état juste avant/après
  `notifyListeners()`, et dans `database_service.dart` pour vérifier les
  requêtes SQL générées.
- **`flutter analyze`** exécuté avant chaque commit (et en CI, voir section
  10) pour détecter les erreurs de typage et les mauvaises pratiques avant
  l'exécution.
- Gestion d'erreurs explicite dans les providers (`_erreur`, exposé aux
  écrans) plutôt que des exceptions non interceptées, pour distinguer les
  erreurs attendues (ex : pas de réseau) des bugs réels.

## 9. Optimisation des performances

- **Limiter les reconstructions de widgets** :
  - `const` sur tous les widgets statiques (icônes, textes fixes) pour que
    Flutter les ignore lors des reconstructions ;
  - les providers ne notifient que le sous-arbre concerné (un provider par
    domaine plutôt qu'un état global unique) ;
  - `ListView.builder` (et non `ListView(children: [...])`) sur les écrans
    Centres et Historique, pour ne construire que les éléments visibles à
    l'écran.
- **Optimisation du stockage local** :
  - index SQL sur les colonnes triées/filtrées fréquemment (`date`, `statut`,
    `heure`) ;
  - une seule connexion SQLite réutilisée (singleton `DatabaseService`) au
    lieu d'ouvrir/fermer la base à chaque requête ;
  - requêtes ciblées (`where`, `orderBy`) plutôt que charger toute une table
    puis filtrer côté Dart, quand c'est possible.
- **Fluidité générale** :
  - opérations d'accès aux données toujours asynchrones (`Future`/`await`),
    jamais bloquantes sur le thread UI ;
  - mises à jour "optimistes" côté provider (ex : case à cocher d'un rappel
    mise à jour immédiatement à l'écran, confirmée en base juste après) pour
    une interface qui répond instantanément malgré l'E/S disque ;
  - images et icônes vectorielles (`Icons.*`) plutôt que des bitmaps lourds
    sur les écrans principaux.

## 10. Déploiement et gestion du code source (GitHub)

### Organisation Git
- `main` : version stable, déployable.
- `develop` : intégration des fonctionnalités avant fusion sur `main`.
- une branche par fonctionnalité : `feature/rappels-medicaments`,
  `feature/recherche-centres`, etc., fusionnée dans `develop` via *pull
  request* après relecture.

### Intégration continue
Un workflow GitHub Actions (`.github/workflows/flutter_ci.yml`) s'exécute à
chaque *push* et *pull request* : installation des dépendances, vérification
du formatage (`dart format`), analyse statique (`flutter analyze`) et
exécution des tests (`flutter test --coverage`). Cela évite de fusionner du
code qui casse la compilation ou les tests.

### Préparation du build de production
```bash
flutter build apk --release        # Android
flutter build appbundle --release  # Android (Play Store)
flutter build ios --release        # iOS (nécessite macOS + Xcode)
```

### Fichiers à ne pas versionner
Le `.gitignore` fourni exclut notamment `.dart_tool/`, `/build/`,
`pubspec.lock` (à discuter selon la politique de l'équipe) et surtout tout
fichier `*.db`, afin de ne jamais committer de données de santé réelles.

---

## Lancer le projet

```bash
flutter pub get
flutter run
```

> Ce projet a été rédigé dans un environnement sans SDK Flutter installé : le
> code n'a donc pas pu être compilé ici. Après `flutter pub get`, exécutez
> `flutter analyze` puis `flutter run` pour vérifier qu'il n'y a pas
> d'erreur liée à la version exacte de votre SDK Flutter/Dart.
