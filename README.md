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
