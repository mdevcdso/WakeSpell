# WakeSpell

Réveil connecté qu'on éteint en lançant des sorts avec l'Apple Watch.

## Concept

1. On programme l'alarme sur l'iPhone.
2. À l'heure prévue, le réveil (ESP32 + LED + buzzer) sonne et devient un « boss » avec une barre de vie.
3. La montre demande des sorts au hasard. Les gestes sont détectés par le gyroscope et l'accéléromètre.
4. Chaque sort réussi fait perdre de la vie au boss. L'alarme s'arrête quand il arrive à zéro.

## Objectifs

- [ ] 3 sorts
- [ ] 1 boss
- [ ] Un portail de statistiques
- [ ] Un mode entraînement

## Démarrer

**Prérequis :** Xcode (testé avec la version 27.2) avec les simulateurs iOS et watchOS, Docker, et Node.js pour les tests de l'API.

### 1. Récupérer le projet

```bash
git clone https://github.com/mdevcdso/WakeSpell.git
cd WakeSpell
```

### 2. Appairer un iPhone et une Apple Watch simulés

Xcode fournit souvent des paires toutes prêtes. Pour les voir :

```bash
xcrun simctl list pairs
```

Choisir une paire aux versions proches, par exemple iOS 18.1 avec watchOS 11.1, ou iOS 27.2 avec watchOS 27.2. S'il n'y en a pas, en créer une avec les identifiants donnés par `xcrun simctl list devices` :

```bash
xcrun simctl pair ID_DE_LA_MONTRE ID_DE_L_IPHONE
```

### 3. Lancer les apps

Ouvrir `app/WakeSpell.xcodeproj`, puis, dans la barre du haut de Xcode :

1. Schéma **WakeSpell** + l'iPhone de la paire, puis ⌘R.
2. Schéma **WakeSpell WatchKit App** + la montre de la paire, puis ⌘R.
3. Si l'app iPhone s'est fermée, la rouvrir depuis l'écran d'accueil du simulateur.

« mismatched platform » à côté d'un appareil veut dire que le mauvais schéma est sélectionné. Cliquer sur une cible dans la liste TARGETS ne change pas le schéma.

### 4. Lancer l'API

Copier la configuration, puis choisir un mot de passe dans `api/.env` :

```bash
cp api/.env.example api/.env
```

Démarrer l'API, le broker MQTT et un faux ESP32 :

```bash
docker compose -f api/compose.yaml --profile simulateur up --build -d
```

Envoyer un sort. La réponse attendue ressemble à `{"spell":"tornado","deviceMs":3.3}` :

```bash
curl -X POST http://localhost:3000/spells -H 'Content-Type: application/json' -d '{"spell":"tornado"}'
```

Tout arrêter :

```bash
docker compose -f api/compose.yaml --profile simulateur down
```

Lancer les tests :

```bash
npm --prefix api install
npm --prefix api test
```

## Ce qu'on peut faire aujourd'hui

| | État |
| --- | --- |
| Programmer une alarme sur l'iPhone et la voir sur la montre | FAIT |
| Combattre le boss en mode entraînement | FAIT avec un bouton dans le simulateur |
| Lancer les sorts par gestes | codé, jamais testé sur une vraie montre |
| Envoyer un sort à l'API, qui le transmet en MQTT | FAIT avec `curl` et un faux ESP32 |
| Faire sonner le réveil à l'heure prévue | A DEVELOPPER |
| Envoyer les sorts de la montre à l'API | A DEVELOPPER |
| Allumer la LED du vrai ESP32 | A DEVELOPPER |
| Portail de statistiques | A DEVELOPPER |

## Architecture

```mermaid
flowchart LR
    iPhone[App iOS] -- HTTPS --> API[API REST - Docker]
    Watch[App watchOS - Core Motion] -- HTTPS --> API
    Portail[Portail de statistiques] -- HTTPS --> API
    API <-- MQTT --> ESP32[ESP32 + LED + buzzer]
```

## Organisation du dépôt

| Dossier | Contenu |
| --- | --- |
| [`app/`](app/) | Projet Xcode : apps iOS et watchOS |
| [`firmware/`](firmware/) | Code de l'ESP32 |
| [`api/`](api/) | API REST, Docker et portail de statistiques |
| [`docs/`](docs/) | Sujet du projet et documentation |

## Première étape : prototype technique

Valider la chaîne montre → API → LED de l'ESP32 et mesurer la latence.

Les messages échangés sont décrits dans [`api/README.md`](api/README.md) : chaque tâche peut avancer séparément.

- [x] API et broker MQTT, testés avec un faux ESP32
- [ ] **Firmware** (`firmware/`) : se connecter au Wi-Fi et au broker, allumer la LED à la réception d'un sort, puis envoyer la confirmation
- [ ] **Montre** (`app/`) : envoyer le sort à l'API quand il réussit, dans `castSpell()` de `BattleInterfaceController.swift`
- [ ] **Latence** : mesurer sur la montre le temps entre l'envoi et la réponse, et le comparer à `deviceMs`
- [ ] **HTTPS** : l'API est en HTTP pour l'instant
- [ ] **Intégration continue** : compiler l'app et lancer les tests de l'API (`npm test`)

## Travailler à plusieurs

- `main` doit toujours rester fonctionnelle.
- Une branche par fonctionnalité, par exemple `feature/detection-gestes`, puis une pull request.
- Ne jamais commiter de mot de passe, de clé ou de certificat : utiliser un fichier `.env` ou `secrets.h`, ignorés par Git.
