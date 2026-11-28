# The Scary Night — Prototype Roblox

Scripts Luau du prototype : **prologue « L'arrivée »**, **clés et portes**, **armoires pour se cacher** et **le Majordome**.

- Document de conception : [GDD.md](GDD.md)
- Liste des sons à produire : [SONS.md](SONS.md)

---

## 1. Ce que contient le dossier

```
src/
  ReplicatedStorage/Shared/          → ReplicatedStorage > Shared (dossier)
    Config.lua        (ModuleScript)  tous les réglages + identifiants des sons
    Strings.lua       (ModuleScript)  textes français / anglais
    Remotes.lua       (ModuleScript)  communication serveur ↔ joueurs
    SoundUtil.lua     (ModuleScript)  lecture des sons
    ClientFX.lua      (ModuleScript)  écran noir, titres, tremblements
  ServerScriptService/               → ServerScriptService > TheScaryNight (dossier)
    GameState.lua           (ModuleScript)
    Util.lua                (ModuleScript)
    DoorSystem.server.lua   (Script)  clés et portes
    HidingSystem.server.lua (Script)  armoires
    Majordome.server.lua    (Script)  le monstre « chargeur »
    Prologue.server.lua     (Script)  l'arrivée à l'hôtel
  StarterPlayer/StarterPlayerScripts/ → StarterPlayer > StarterPlayerScripts > TheScaryNight (dossier)
    Effects.client.lua      (LocalScript)  lumières, messages, traductions
    Hiding.client.lua       (LocalScript)  caméra de cachette, souffle
    Prologue.client.lua     (LocalScript)  cinématiques
```

## 2. Installer les scripts dans Roblox Studio

### Option A : copier-coller (aucun outil à installer)
1. Dans l'Explorateur de Studio, créez les dossiers indiqués à droite des flèches ci-dessus.
2. Pour chaque fichier, créez un objet du **type indiqué entre parenthèses** :
   - `.server.lua` → **Script**
   - `.client.lua` → **LocalScript**
   - les autres `.lua` → **ModuleScript**
3. Donnez-lui le nom du fichier **sans l'extension** (ex. `DoorSystem`, `Config`), puis collez-y le contenu du fichier.

### Option B : Rojo (synchronisation automatique)
1. Installez [Rojo](https://rojo.space) et son plugin Studio.
2. Dans ce dossier : `rojo serve`
3. Dans Studio : plugin Rojo → **Connect**. Les scripts se mettent à jour à chaque modification.

### Option C : connexion MCP
Si Claude est connecté à votre Roblox Studio (voir la documentation Roblox sur le serveur MCP), il peut créer les scripts directement.

## 3. Construire le niveau de test

Les scripts reconnaissent les objets grâce à des **tags** et des **attributs**.
- **Tag** : sélectionnez l'objet → fenêtre Propriétés → section **Tags** → `+`.
- **Attribut** : sélectionnez l'objet → fenêtre Propriétés → section **Attributs** → `+`.

### Le prologue
Créez un dossier `Workspace > Prologue` :

| Nom | Type | Rôle |
|---|---|---|
| `Elevator` | Model (avec PrimaryPart) | La cabine d'ascenseur au rez-de-chaussée |
| ↳ `ElevatorZone` | Part invisible, CanCollide off | Remplit l'intérieur de la cabine |
| ↳ `DoorLeft`, `DoorRight` | Parts ancrées | Portes coulissantes, **construites fermées**, non soudées |
| `Floor1Target` | Part invisible | Position de la PrimaryPart de la cabine à l'étage 1 |
| `Floor1Landing` | Part invisible | Le palier de l'étage 1, devant l'ascenseur |
| `MonsterDoor` | Model avec `Panel` + `Hinge` | La porte de la chambre d'où sort le monstre |
| `MonsterSpawn` | Part invisible | Où apparaît Damn Nocturne, dans cette chambre |
| `Chapter1Spawn` | Part invisible | Le lit de la chambre 001, où l'on se réveille |

Placez aussi une **SpawnLocation** à l'entrée de l'hôtel, au début du long couloir.

Le monstre : `ServerStorage > Monsters > DamnNocturne` (Model avec PrimaryPart, toutes les Parts **Anchored** et **CanCollide off**). Ajoutez-lui une Attachment nommée `Face` au niveau du visage, c'est là que la caméra regarde pendant l'attaque. Pour tester, un simple bloc noir de 3 × 8 × 2 studs suffit.

### Portes, clés, armoires, lumières

| Objet | Tag | Contenu / attributs |
|---|---|---|
| Porte | `Door` | Model avec `Panel` (battant, ancré) et `Hinge` (petite Part ancrée sur l'axe). Attributs : `DoorNumber` (number), `KeyId` (string, facultatif, ex. `"001"`), `OpenAngle` (facultatif, 90 ou -90) |
| Clé | `Key` | Part ou Model. Attribut `KeyId` (string, ex. `"001"`) |
| Armoire | `Wardrobe` | Model avec `HidePoint` (Part invisible à l'intérieur, face avant tournée vers les portes) et `ExitPoint` (facultatif) |
| Lumière | `HotelLight` | Toute Part ou lampe contenant une PointLight, SpotLight ou SurfaceLight |
| Trajet du Majordome | `MonsterNode` | Parts invisibles au centre des salles. Attributs `Room` (number) et `Order` (facultatif) |

Le Majordome : `ServerStorage > Monsters > Majordome`, construit comme Damn Nocturne.

**Niveau de test conseillé :** le prologue, puis la chambre 001 et 5 salles. Chaque salle a une porte numérotée verrouillée, une clé, une armoire, une lampe et un `MonsterNode`. Pour voir le Majordome tout de suite, mettez `DebugAlwaysSpawn = true` et `FirstDoor = 1` dans `Config`.

## 4. Les sons

Remplacez les `rbxassetid://0` de `Config.Sounds` par les identifiants de vos sons importés dans Roblox. Un son resté à `0` est ignoré, ce qui permet de tester sans les sons. Les sons à produire avec ElevenLabs sont listés dans [SONS.md](SONS.md).

## 5. Tester

Dans Studio : **Test → Play** pour jouer seul, ou **Test → Clients and Servers** avec 2 joueurs pour le multijoueur.

À vérifier :
- [ ] Le couloir, puis l'ascenseur : les portes se ferment, la cabine vibre, l'indicateur passe de RDC à ÉTAGE 1
- [ ] À l'étage 1, l'ascenseur casse et tombe après la sortie des joueurs
- [ ] Les lumières vacillent, la porte s'ouvre à la volée, Damn Nocturne attrape le joueur, puis écran noir et « FIN DU PROLOGUE »
- [ ] Réveil dans la chambre 001 avec « CHAPITRE 1 »
- [ ] Une porte verrouillée refuse sans la clé, puis s'ouvre une fois la clé ramassée
- [ ] Se cacher, sortir avec E, test de souffle après 15 secondes, expulsion en cas d'échec
- [ ] Le Majordome tue les joueurs visibles et épargne ceux qui sont cachés
- [ ] Les textes s'affichent en français ou en anglais selon la langue du compte

Les messages qui commencent par `[TSN]` dans la fenêtre **Output** indiquent un objet mal configuré et précisent lequel.

## 6. Limites connues du prototype

- Les salles sont construites à la main. La génération aléatoire viendra à l'étape 2.
- Pas encore d'écran de mort ni de points de passage : un joueur mort réapparaît dans la chambre 001.
- Le prologue est joué une seule fois par serveur. Le lobby avec ses ascenseurs de groupe viendra plus tard.
- Les monstres traversent les murs : c'est voulu pour le Majordome, et c'est provisoire pour Damn Nocturne.
