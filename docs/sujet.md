# Sujet soumis

**Nom :** WakeSpell - réveil connecté qu'on éteint en lançant des sorts avec l'Apple Watch

**Concept :** on programme l'alarme sur l'iPhone. À l'heure prévue, le réveil (ESP32 + LED + buzzer) sonne et devient un « boss » avec une barre de vie. La montre demande des sorts au hasard, et les gestes sont détectés par le gyroscope et l'accéléromètre. Chaque sort réussi fait perdre de la vie au boss, et l'alarme s'arrête quand il arrive à zéro.

**Technos :** iOS et watchOS, Core Motion, ESP32, API REST sous Docker, HTTPS et MQTT, et GitHub avec intégration continue.

**Objectif :** 3 sorts, 1 boss, un portail de statistiques et un mode entraînement.

On commencerait par un prototype technique (montre → API → LED de l'ESP32) pour valider la chaîne et mesurer la latence.
