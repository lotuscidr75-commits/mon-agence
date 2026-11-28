# The Scary Night — Sons à produire

Les sons se génèrent avec **ElevenLabs → Sound Effects**. Les descriptions sont en anglais, car le générateur donne de meilleurs résultats dans cette langue.

**Méthode :**
1. Générez 3 ou 4 variantes de chaque son et gardez la meilleure.
2. Exportez en **MP3** ou **OGG**, pas plus de 7 minutes ni de 20 Mo par fichier.
3. Dans Roblox Studio : **Asset Manager → Import**, ou sur le site Creator Hub → **Créations → Audio**. Un compte avec identité vérifiée peut importer davantage de sons par mois.
4. Copiez l'identifiant (`rbxassetid://123456789`) dans `src/ReplicatedStorage/Shared/Config.lua`, à la ligne correspondante de `Config.Sounds`.

## Prologue

| Clé dans Config | Description à donner à ElevenLabs | Durée |
|---|---|---|
| `ElevatorDoor` | 1920s brass elevator scissor gate and doors sliding closed, metallic rattle, heavy clunk at the end | 2 s |
| `ElevatorHum` | old elevator ascending, steady mechanical hum, cables creaking, faint rattling, loopable | 6 s, en boucle |
| `ElevatorDing` | vintage brass elevator bell ding, single clear chime, slight reverb in a hotel hallway | 1,5 s |
| `ElevatorBreak` | elevator cable snapping violently, metal screech, sparks crackling, sudden mechanical failure | 3 s |
| `ElevatorCrash` | heavy elevator cabin crashing at the bottom of a deep shaft, distant, echoing metal impact | 3 s |
| `DoorSlam` | wooden hotel room door violently flung open and hitting the wall, loud bang | 1 s |
| `NocturneGrowlShort` | low guttural monster growl behind a closed door, muffled, menacing | 2 s |
| `NocturneGrowl` | **le « GRRRR »** : extremely loud, long, deafening monster roar up close, deep and distorted, rising in intensity, horror jump scare | 4 s |

## Portes, clés, armoires

| Clé dans Config | Description | Durée |
|---|---|---|
| `DoorOpen` | old wooden hotel door creaking open slowly, brass handle turning | 1,5 s |
| `DoorLocked` | locked door handle rattling, brass lock clicking, door won't open | 1 s |
| `KeyPickup` | small brass key picked up, light metallic jingle | 0,5 s |
| `WardrobeOpen` | old wooden wardrobe door opening and closing quickly, creak and soft thud | 1 s |
| `Heartbeat` | fast heavy heartbeat, muffled, tense, close to the ear | 2 s |

## Le Majordome

| Clé dans Config | Description | Durée |
|---|---|---|
| `ServiceBell` | hotel reception service bell, single ding, then eerie silence, slight echo | 2 s |
| `MajordomeRush` | fast approaching rushing wind with distorted whispers and rattling glass, terrifying, loopable | 4 s, en boucle |

## Voix (plus tard, avec la voix ElevenLabs)

| Réplique | Personnage | Langues |
|---|---|---|
| « Mesdames et messieurs… que cette fête ne finisse jamais. » | Edgar Halloway (cinématique « Minuit ») | FR + EN (doublage) |
| Chuchotements dans les couloirs | Ambiance | FR + EN |

**Conseil :** créez une voix grave et élégante pour Edgar Halloway, avec un accent un peu suranné. Gardez-la dans votre bibliothèque ElevenLabs pour que la voix reste la même dans toutes les mises à jour.
