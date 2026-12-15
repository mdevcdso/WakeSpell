# API REST

Reçoit les sorts de la montre et les transmet à l'ESP32 en MQTT.

## Lancer

```bash
cp .env.example .env
```

Choisir un mot de passe dans `.env`, puis :

```bash
docker compose up --build
```

Sans carte ESP32, un faux ESP32 peut répondre à sa place :

```bash
docker compose --profile simulateur up --build
```

Ne pas le lancer en même temps que la vraie carte : les deux répondraient.

## Contrat entre les parties

| De → vers | Canal | Contenu |
| --- | --- | --- |
| Montre → API | `POST /spells` | `{"spell": "tornado"}` (`lightning`, `tornado` ou `shield`) |
| API → montre | réponse 200 | `{"spell": "tornado", "deviceMs": 12.3}` |
| API → ESP32 | MQTT `wakespell/spell` | `{"id": "...", "spell": "tornado"}` |
| ESP32 → API | MQTT `wakespell/ack` | `{"id": "..."}`, envoyé une fois la LED allumée |

`deviceMs` est l'aller-retour API → ESP32 → API. Erreurs : 400 sort inconnu, 503 broker injoignable, 504 pas de réponse de l'ESP32 en 2 s.
