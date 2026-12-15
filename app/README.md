# App iOS et watchOS

Ouvrir `WakeSpell.xcodeproj` dans Xcode. Le projet part de la base storyboard + WatchKit Extension du cours (ClickTimer, BomberWatch), car Xcode 27 ne propose plus ce modèle.

| Cible | Contenu |
| --- | --- |
| `WakeSpell` | App iPhone : programmation de l'alarme |
| `WakeSpell WatchKit App` | Storyboard de la montre |
| `WakeSpell WatchKit Extension` | Code Swift de la montre |

## Lancer le projet

1. Choisir un iPhone simulé **appairé** à une Apple Watch (Window › Devices and Simulators).
2. Lancer le schéma `WakeSpell` sur l'iPhone.
3. Lancer le schéma `WakeSpell WatchKit App` sur la montre appairée.

Le simulateur n'a pas de capteurs de mouvement : un bouton « Lancer le sort » y remplace les gestes. Il est masqué sur une vraie montre.

Ne pas renommer les cibles : le storyboard de la montre dépend du module `WakeSpell_WatchKit_Extension`.

## Fichiers principaux

| Fichier | Rôle |
| --- | --- |
| `Spell.swift` | Les 3 sorts et leurs consignes |
| `Battle.swift` | Vie du boss, tirage des sorts, durée du combat |
| `SpellDetector.swift` | Reconnaissance des gestes avec Core Motion |
| `PhoneSession.swift` / `WatchSession.swift` | Échange de l'alarme avec WatchConnectivity |

| Sens | Message | Réponse |
| --- | --- | --- |
| Montre → iPhone | `["action": "alarm"]` | `["status": 0, "alarm": "07:30"]`, ou `["status": 1]` sans alarme |
| iPhone → montre | `["action": "alarm", "alarm": "07:30"]` | aucune |

## À faire

- [ ] Calibrer les seuils de `SpellDetector` sur une vraie montre
- [ ] Vérifier sur une vraie montre que la détection continue si l'écran s'éteint pendant un geste
- [ ] Envoyer l'alarme et les sorts réussis à l'API
- [ ] Lancer le combat quand le réveil sonne (seul l'entraînement existe)
