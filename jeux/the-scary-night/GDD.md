# THE SCARY NIGHT — Game Design Document

> Version 0.3 — document de travail
> Plateforme : Roblox (PC, mobile, console, tablette)
> Genre : horreur / survie / escape — coopératif 1 à 4 joueurs
> Ambiance : hôtel de luxe Art déco, 1929
> Langues : français et anglais

---

## 1. Le pitch

**31 décembre 1929, Grand Hôtel Halloway.** Le plus bel hôtel de la ville organise le réveillon du Nouvel An. À minuit, l'horloge du hall s'arrête. Les lumières vacillent, la musique du gramophone ralentit… et la nuit ne se termine plus.

Le joueur se réveille dans la **chambre 001**. Pour s'échapper, il doit traverser **100 portes**, trouver les **clés** qui les ouvrent, et survivre aux anciens employés de l'hôtel devenus des créatures. Seule échappatoire quand ils approchent : **se cacher dans les armoires**.

S'il atteint le hall avant l'aube, il passe la porte tournante et sort enfin de la nuit.

**Accroche (page Roblox) :** *"Check in. Find the keys. Hide. Survive the night."*

---

## 2. L'univers

### 2.1 L'hôtel
- **Le Grand Hôtel Halloway**, ouvert en 1923 par le millionnaire **Edgar Halloway**.
- Le style : Art déco. Dorures, marbre noir, velours vert émeraude et rouge bordeaux, lustres en cristal, papier peint géométrique, ascenseurs à grille en laiton.
- **Le secret** : ruiné par le krach boursier d'octobre 1929, Halloway refuse de perdre son hôtel. Lors du réveillon, il fait un pacte pour que « la fête ne finisse jamais ». Depuis, l'hôtel retient tous ceux qui y entrent, et le personnel continue son service… à sa manière.

### 2.2 Le ton
- Horreur **« frisson »** plutôt que gore, pour rester accessible aux adolescents et obtenir le label de maturité **Moderate**.
- Des contrastes : le luxe et la fête (confettis, coupes de champagne, jazz) face à la décomposition et au silence.
- Des **notes et journaux** du personnel racontent l'histoire, petit à petit, aux joueurs curieux.

### 2.3 Le personnage du joueur
- Chaque joueur joue avec **son propre avatar Roblox**. C'est ce qu'attendent les joueurs de la plateforme, et ça rend les clips partagés sur les réseaux plus personnels.
- Pour rester dans l'univers, l'avatar reçoit à son arrivée un **accessoire d'époque** : une carte de clé de chambre en laiton accrochée à la ceinture, et la lanterne. Les cosmétiques payants (smoking, robe charleston) complètent le style 1929 sans l'imposer.
- Dans l'histoire, les joueurs sont des **invités arrivés en retard au réveillon**, juste après minuit, quand l'hôtel est déjà pris au piège.

### 2.4 Les langues
- **Français et anglais** dès le lancement.
- Tous les textes du jeu (interface, notes, journaux, objets) passent par le **tableau de localisation** de Roblox, avec une version française et une version anglaise rédigées à la main. La traduction automatique de Roblox couvre les autres langues en complément.
- Les voix (narrateur, Edgar Halloway, chuchotements) sont enregistrées **dans les deux langues** avec ElevenLabs : la voix originale en anglais, puis le doublage en français avec la même voix.
- La page Roblox (titre, description, vignettes) existe aussi en deux versions.

---

## 3. La boucle de jeu

```
Entrer dans une salle → Fouiller (tiroirs, commodes, valises)
   → Trouver la clé → Ouvrir la porte suivante
   → Un monstre s'annonce (signe d'alerte) → Se cacher / réagir
   → Porte suivante… jusqu'à la porte 100
```

### 3.1 Partie type
- **Durée** : 20 à 35 minutes pour une partie complète.
- **Joueurs** : 1 à 4, en coopération.
- **Mort** : le joueur mort devient **spectateur** jusqu'au prochain point de passage, où il peut être réanimé.
- **Points de passage** : portes 25, 50 et 75 (les ascenseurs de service).

### 3.2 Les contrôles

| Action | PC | Mobile / tablette | Manette |
|---|---|---|---|
| Se déplacer | ZQSD / WASD | Joystick | Stick gauche |
| Interagir (ouvrir, fouiller, se cacher) | E | Bouton à l'écran | X / carré |
| S'accroupir | Ctrl ou C | Bouton | B / rond |
| Allumer la lanterne | F | Bouton | Y / triangle |
| Retenir sa respiration (caché) | Espace | Bouton | A / croix |

### 3.3 La cinématique d'introduction : « Minuit »
Durée : **40 secondes environ**, jouée au début de chaque partie et **passable** dès la deuxième fois. Elle est réalisée **directement dans Roblox Studio** (caméra animée sur le décor du jeu), pour fonctionner sur tous les appareils.

| Temps | Image | Son |
|---|---|---|
| 0 – 8 s | La salle de bal en pleine fête : lustres, confettis, couples qui dansent, orchestre de jazz. | Jazz entraînant, rires, verres qui trinquent. |
| 8 – 14 s | Gros plan sur Edgar Halloway, coupe de champagne levée, sur l'estrade. | Halloway : *« Mesdames et messieurs… que cette fête ne finisse jamais. »* |
| 14 – 22 s | Les invités comptent à rebours vers la grande horloge du hall. 10… 3, 2, 1… | Foule qui compte, la musique monte. |
| 22 – 26 s | **Minuit.** L'horloge sonne un coup… puis les aiguilles **se figent**. | Un seul coup de cloche, puis un silence total. |
| 26 – 32 s | Les lumières vacillent. Les invités ont disparu. Les confettis restent suspendus dans l'air. | Le gramophone ralentit et se déforme. |
| 32 – 38 s | Dehors, sous la neige, un taxi dépose l'avatar du joueur devant l'hôtel. Il est en retard pour le réveillon. | Vent, moteur qui s'éloigne, jazz étouffé derrière les portes. |
| 38 – 40 s | Titre : **THE SCARY NIGHT**. | Coup sourd. Le prologue commence. |

### 3.4 Le prologue : « L'arrivée »
Le prologue est **jouable**, puis il bascule en cinématique. Il dure **2 à 3 minutes**. Il présente l'hôtel, installe la peur et explique pourquoi le joueur se réveille dans la chambre 001.

| Étape | Ce qui se passe | Ce que fait le joueur |
|---|---|---|
| 1. L'entrée | Le joueur pousse la porte tournante. Le hall est désert, les confettis flottent, l'horloge est arrêtée sur minuit. | Il marche librement. |
| 2. Le long couloir | Un très long couloir Art déco mène aux ascenseurs. Lustres, portraits, tapis émeraude. Rien ne se passe… et c'est ce qui inquiète. | Il avance, explore, lit une première note. |
| 3. L'ascenseur | Le groupe entre dans la cabine. La grille et les portes se referment, la cabine vibre et monte. L'indicateur passe de RDC à ÉTAGE 1. | Il attend les autres joueurs (8 secondes maximum). |
| 4. L'étage 1 | « Ding. » Les portes s'ouvrent sur un couloir sombre. Dès que les joueurs sont sortis, le câble casse : étincelles, portes qui claquent, la cabine tombe dans le vide. | Plus de retour possible. |
| 5. Le silence | Trois secondes de silence total. Puis un grognement derrière une porte de chambre. | Il se fige. |
| 6. Damn Nocturne | Les lumières vacillent et clignotent. La porte s'ouvre à la volée et **Damn Nocturne** surgit, fonce sur le joueur le plus proche et **l'attrape par le col**. Il le soulève, face à face. | Commandes bloquées. La victime voit le monstre en gros plan, les autres regardent la scène. |
| 7. GRRRR | Un **long et bruyant « GRRRR » assourdissant**, gros tremblement de l'image. | — |
| 8. Le noir | Écran noir : **FIN DU PROLOGUE**. | — |
| 9. Le réveil | Les joueurs se réveillent dans la **chambre 001** : **CHAPITRE 1 — Les chambres**. Damn Nocturne les y a enfermés. | La partie commence. |

Ce prologue est aussi un **excellent support marketing** : la scène de l'ascenseur qui casse et l'attaque de Damn Nocturne sont le contenu idéal pour un trailer et des clips de réaction sur TikTok et les Shorts.

---

## 4. La structure de l'hôtel (100 portes)

Les portes portent des **numéros de chambre** (001 à 100). Les salles sont générées **au hasard** à partir d'un catalogue de modèles, avec des salles fixes aux étapes clés : chaque partie est différente.

| Portes | Zone | Particularités |
|---|---|---|
| Prologue | **L'arrivée** | Hall, long couloir, ascenseur, étage 1. Rencontre avec Damn Nocturne (voir 3.4). |
| 001 – 024 | **Les chambres** | Couloirs, suites, salles de bain. Introduction des clés, des armoires et du premier monstre. |
| 025 | **Ascenseur de service** | Point de passage. Boutique (pièces d'or). |
| 026 – 049 | **Le fumoir et la bibliothèque** | Pièces sombres, rayonnages. Apparition du Comptable (discrétion obligatoire). |
| 050 | **Ascenseur de service** | Point de passage. |
| 051 – 074 | **Les cuisines et la buanderie** | Vapeur, chariots, placards à linge. Apparition du Groom (poursuite). |
| 075 | **Ascenseur de service** | Point de passage. |
| 076 – 099 | **La salle de bal** | Grandes salles, lustres, piste de danse. Apparition de la Danseuse. |
| 100 | **Le hall d'entrée** | Affrontement final contre Edgar Halloway, puis course vers la porte tournante. |

### 4.1 Catalogue de salles (version 1)
Objectif : **30 modèles de salles** au lancement.
- Couloir droit, couloir en L, suite double, salle de bain, placard à balais, salon privé
- Bibliothèque à étages, fumoir, salle de billard
- Cuisine, chambre froide, buanderie, cave à vins
- Salle de bal, vestiaire, bar, scène de l'orchestre

### 4.2 Les cachettes
- **Armoires** (chambres), **placards à linge** (buanderie), **horloges de parquet** (couloirs), **malles de voyage** (vestiaires).
- Chaque salle contient **au moins une cachette**, sauf les salles « piège » signalées par une lumière rouge sous la porte (plus de butin, plus de risque).

---

## 5. Les mécaniques

### 5.1 Clés et portes
- La plupart des portes sont **verrouillées**. La clé se trouve dans la salle : tiroir, sous un oreiller, dans une valise, sur un plateau.
- Chaque clé porte une **étiquette en laiton** avec le numéro de la porte qu'elle ouvre.
- **Le passe-partout** (rare) ouvre n'importe quelle porte une fois.
- Certaines portes demandent une petite énigme : un code sur le coffre-fort, un levier dans un monte-plats, une horloge à remettre à l'heure.

### 5.2 Se cacher
1. Le joueur s'approche d'une armoire et appuie sur **E**.
2. La caméra passe en **vue intérieure**, à travers la fente des portes.
3. Le joueur devient **invisible** pour les monstres qui en dépendent.
4. **Limite** : au bout de **15 secondes**, le cœur s'accélère et un indicateur de **souffle** apparaît. Il faut appuyer sur Espace au bon moment pour retenir sa respiration. En cas d'échec, le joueur est **expulsé** de l'armoire.
5. Une même armoire ne peut pas servir deux fois de suite à moins de 30 secondes d'écart (« elle grince »).

### 5.3 La lumière
- Certaines salles sont plongées dans le noir. La **lanterne** (objet de départ) éclaire mais **s'use** : il faut trouver des **briquets** et de l'**huile** pour la recharger.
- Les lumières qui **vacillent** signalent toujours l'arrivée d'un monstre.

### 5.4 Objets

| Objet | Effet | Où le trouver |
|---|---|---|
| Lanterne | Éclaire les salles sombres | Objet de départ |
| Fiole d'huile | Recharge la lanterne | Tiroirs |
| Sels à respirer | Soigne / donne un regain d'endurance | Salles de bain |
| Passe-partout | Ouvre une porte sans clé | Rare, coffres-forts |
| Pièces d'or | Monnaie de la boutique des ascenseurs | Partout |
| Montre à gousset | Indique le temps avant le passage du Majordome | Boutique |

---

## 6. Les monstres

Tous les monstres sont **originaux** et liés à l'histoire de l'hôtel. Chacun suit **une règle claire** que le joueur peut apprendre.

### 6.0 Damn Nocturne — le gardien de la nuit
- **Rôle** : l'antagoniste du prologue et le visage du jeu. C'est lui qui « accueille » les nouveaux arrivants et les enferme dans leur chambre.
- **Apparence** (à concevoir) : une silhouette immense en livrée de nuit déchirée, qui se fond dans l'ombre. On ne distingue bien que son visage quand il attrape sa victime.
- **Signature sonore** : le long « GRRRR » assourdissant. Ce son doit devenir **la marque du jeu**, celui que les joueurs reconnaissent dans les vidéos.
- **Dans le prologue** : scène scriptée, impossible de lui échapper.
- **Dans le reste du jeu** : à définir (voir section 15).

### 6.1 Le Majordome — *The Butler*
- **Zone** : partout, à partir de la porte 005.
- **Signe d'alerte** : une **sonnette de réception** retentit (« ding ! »), puis les lumières vacillent pendant 3 à 5 secondes.
- **Comportement** : il traverse les salles **en ligne droite à très grande vitesse**, de la porte d'entrée vers la sortie.
- **Survivre** : se **cacher** avant son passage.
- **Variante (après la porte 50)** : il fait **demi-tour** et repasse une seconde fois. Il ne faut pas sortir trop vite.

### 6.2 Le Comptable — *The Accountant*
- **Zone** : le fumoir et la bibliothèque.
- **Signe d'alerte** : le bruit d'une **machine à calculer** et de pages qu'on tourne.
- **Comportement** : il est **aveugle** mais entend tout. Il se dirige vers le moindre bruit (course, tiroir ouvert brutalement, objet qui tombe).
- **Survivre** : **s'accroupir** et avancer lentement. Lancer un objet pour faire diversion.

### 6.3 Le Groom — *The Bellhop*
- **Zone** : les cuisines et la buanderie.
- **Signe d'alerte** : un **chariot à bagages** qui grince au loin, et un sifflement.
- **Comportement** : il **traque** le joueur le plus proche à travers les salles (recherche de chemin).
- **Survivre** : le semer, **refermer les portes** derrière soi (il perd 2 secondes à chaque porte) ou se cacher hors de sa vue.

### 6.4 La Danseuse — *The Dancer*
- **Zone** : la salle de bal.
- **Signe d'alerte** : un **gramophone** se met à jouer une valse.
- **Comportement** : tant que la musique joue, elle **danse vers les joueurs qui bougent**. Quand la musique s'arrête, elle s'immobilise.
- **Survivre** : **rester immobile** pendant la musique, avancer pendant le silence.

### 6.5 Le boss final — Edgar Halloway
- **Zone** : le hall d'entrée, porte 100.
- **Déroulé** :
  1. **Phase 1** : Halloway, géant et à moitié transformé en horloge, bloque la porte tournante. Les joueurs doivent remettre en marche les **3 aiguilles de la grande horloge** (trois leviers répartis dans le hall), pendant qu'il les cherche.
  2. **Phase 2** : l'horloge sonne 6 h, l'aube se lève. Course-poursuite finale vers la sortie pendant que le hall s'effondre.
- **Fin** : les survivants sortent sur les marches de l'hôtel, au lever du soleil. Écran de victoire et récompenses.

### 6.6 Les fausses alertes
Pour entretenir la tension : bruits de pas, coups frappés aux portes, rires lointains, portrait qui suit du regard. **Aucun danger**, juste du stress.

---

## 7. La progression

### 7.1 Récompenses
- **Pièces d'or** : gagnées en partie, dépensées dans les boutiques des ascenseurs (objets pour la partie en cours).
- **Médailles** : gagnées à la fin de chaque partie selon la porte atteinte. Elles débloquent des **objets de départ** et des **cosmétiques**.
- **Succès (badges Roblox)** : « Première nuit », « Atteindre la porte 50 », « Survivre au Majordome 10 fois », « Finir sans se cacher », etc.

### 7.2 Modes de jeu
- **Version 1** : mode normal.
- **Mise à jour 1** : mode **« Nuit blanche »** (difficile) : monstres plus rapides, armoires limitées, pas de point de passage.
- **Plus tard** : nouvel étage (le toit-terrasse ou les sous-sols), événements saisonniers (Halloween, Nouvel An).

---

## 8. Direction artistique

### 8.1 Palette

| Couleur | Usage |
|---|---|
| Noir laqué | Murs, marbre, ombres |
| Or / laiton | Moulures, poignées, ascenseurs, interface |
| Vert émeraude | Velours, tapis des chambres |
| Rouge bordeaux | Salle de bal, rideaux, danger |
| Ivoire | Lumière chaude des lampes |

### 8.2 Interface
- Police de style Art déco pour les titres, police lisible pour le reste.
- Interface **minimale** : inventaire en bas, numéro de porte en haut (comme une plaque de chambre en laiton).
- Lisible sur **téléphone** : la majorité des joueurs Roblox jouent sur mobile.

### 8.3 Production des visuels
- **Concept art** des monstres et des salles : Google AI Studio / Kling (text-to-image), pour guider la modélisation.
- **Modèles 3D** : Roblox Studio + Creator Store (meubles d'époque, à vérifier) + Blender pour les monstres.
- **Icône, vignettes, visuels de communication** : Canva Pro.

---

## 9. Le son

Le son fait la moitié de la peur dans un jeu d'horreur.

| Élément | Outil |
|---|---|
| Musique de fond : jazz des années 1920 déformé, valse du gramophone | Bibliothèques libres de droits ou génération musicale ElevenLabs (selon les crédits disponibles) |
| Signes d'alerte des monstres : sonnette, machine à calculer, chariot, gramophone | ElevenLabs (effets sonores) |
| Voix : chuchotements du Majordome, journal audio d'Edgar Halloway, voix du narrateur | ElevenLabs (voix et clonage), en plusieurs langues grâce au doublage |
| Ambiance : horloge, vent, plancher qui grince | ElevenLabs + Freesound |

Règle : chaque monstre a un **son unique et reconnaissable**. Le joueur doit pouvoir réagir **les yeux fermés**.

---

## 10. Architecture technique (Roblox Studio)

### 10.1 Organisation des scripts

```
ServerScriptService/
  GameManager           -- déroulé de la partie, points de passage, victoire
  RoomGenerator         -- génération aléatoire des salles et des portes
  KeySystem             -- placement des clés, ouverture des portes
  HidingSystem          -- armoires, état « caché », limite de temps
  Monsters/
    Butler              -- le Majordome
    Accountant          -- le Comptable
    Bellhop             -- le Groom
    Dancer              -- la Danseuse
    Halloway            -- le boss final
  DataManager           -- sauvegarde (médailles, succès, cosmétiques)

ReplicatedStorage/
  Rooms/                -- modèles de salles
  Items/                -- objets
  Remotes/              -- communication serveur ↔ joueurs

StarterPlayerScripts/
  CameraController      -- caméra des cachettes, tremblements
  LightingEffects       -- lumières qui vacillent
  UIController          -- inventaire, numéro de porte, menus
```

### 10.2 Services Roblox utilisés
- `ProximityPrompt` : interactions (ouvrir, fouiller, se cacher)
- `PathfindingService` : le Groom et le boss
- `TweenService` : portes, lumières, mouvements des monstres
- `TeleportService` : lobby → partie
- `DataStoreService` : sauvegarde de la progression
- `SoundService` : sons 3D

### 10.3 Règles importantes
- Toute la logique importante tourne **côté serveur** (clés, morts, pièces), pour éviter la triche.
- Les modèles de la Creator Store sont **vérifiés** avant usage (certains cachent des scripts malveillants).
- Optimisation mobile : nombre de pièces limité, salles chargées et déchargées au fil de la progression.

---

## 11. Monétisation (Robux)

Principe : **jamais de « payer pour gagner »**. On paie pour le confort et le style, pas pour la victoire.

| Produit | Type | Prix indicatif |
|---|---|---|
| Lanternes de couleur, tenues d'époque (smoking, robe charleston) | Cosmétiques | 49 – 149 R$ |
| Animations d'entrée dans l'armoire | Cosmétiques | 75 R$ |
| Accès VIP : salon privé dans le lobby, nom doré | Game pass | 199 R$ |
| Réanimation immédiate (1 par partie) | Achat unique en partie | 25 R$ |
| Mode « Nuit blanche » en avant-première | Game pass | 149 R$ |

Les prix seront ajustés selon les premiers résultats.

---

## 12. Le lobby

- **Les marches de l'hôtel**, de nuit, sous la neige du 31 décembre. Enseigne lumineuse « HALLOWAY ».
- Les joueurs forment un groupe dans l'un des **4 ascenseurs** du hall (1 à 4 places). Le compte à rebours lance la partie.
- On y trouve : le tableau des succès, la boutique de cosmétiques, le classement.

---

## 13. Publication

### 13.1 Avant la mise en ligne
- [ ] Remplir le **questionnaire de maturité** de Roblox (objectif : *Moderate*)
- [ ] Icône 512×512 et 3 à 5 vignettes 1920×1080 (Canva Pro)
- [ ] Description optimisée : mots-clés *hotel*, *horror*, *escape*, *keys*, *hide*, *monsters*, *1920s*
- [ ] Trailer de 30 à 60 secondes (Kling + CapCut Pro)
- [ ] Tests avec 10 joueurs minimum (bugs, difficulté, peur)

### 13.2 Lancement et acquisition
- **TikTok / YouTube Shorts** : clips de frayeurs et réactions de joueurs (le format qui fonctionne le mieux pour l'horreur sur Roblox).
- **Publicité Roblox** (*Sponsored Experiences*) : petit budget test au lancement, puis augmentation selon le taux de rétention (voir 13.3).
- **Discord** : communauté, annonces des mises à jour, retours des joueurs.
- **Mises à jour régulières** : un nouveau monstre ou une nouvelle zone toutes les 4 à 6 semaines pour garder les joueurs.

### 13.3 Budget publicitaire (recommandation, à valider)
Le budget n'est pas encore fixé. Recommandation : **ne pas dépenser avant d'avoir prouvé que le jeu retient les joueurs.**

| Phase | Budget indicatif | Objectif | Condition pour passer à la suite |
|---|---|---|---|
| 1. Lancement discret | 0 € | Faire tester 50 à 200 joueurs (amis, Discord, TikTok) et corriger | Pas de bug bloquant, retours positifs |
| 2. Test payant | 100 à 300 € sur 1 à 2 semaines | Mesurer le coût par joueur et la rétention réelle | Bonne rétention à J1 (au moins 1 joueur sur 4 revient le lendemain) |
| 3. Accélération | À fixer selon les résultats de la phase 2 | Augmenter le nombre de joueurs actifs pour remonter dans les recommandations Roblox | Les revenus en Robux couvrent une part croissante des dépenses |

Pendant ce temps, le **contenu organique** (TikTok, Shorts, réactions de joueurs) reste le levier principal et ne coûte que du temps.

---

## 14. Feuille de route

| Étape | Contenu | Durée estimée |
|---|---|---|
| **1. Prototype** | Prologue « L'arrivée », 10 salles, clés, armoires, le Majordome, lumières qui vacillent | 2 à 3 semaines |
| **2. Tranche verticale** | Portes 001 à 025 complètes, sons, interface, boutique de l'ascenseur | 3 à 4 semaines |
| **3. Contenu** | Portes 026 à 099, Comptable, Groom, Danseuse | 4 à 6 semaines |
| **4. Final et lobby** | Boss Halloway, lobby, multijoueur, sauvegarde | 2 à 3 semaines |
| **5. Test et lancement** | Tests, équilibrage, monétisation, trailer, publication | 2 semaines |

**Total estimé : 3 à 4 mois** pour la version 1.

---

## 15. Décisions et questions ouvertes

### Décisions prises
- [x] Personnage : l'avatar Roblox du joueur (section 2.3)
- [x] Langues : français et anglais (section 2.4)
- [x] Cinématique d'introduction : « Minuit » (section 3.3)
- [x] Prologue jouable « L'arrivée » avec Damn Nocturne (section 3.4)

### À décider
- [ ] Budget publicitaire de lancement (recommandation en section 13.3)
- [ ] Orthographe du monstre : « Damn Nocturne » ou « Dame Nocturne » (la Dame de la nuit) ?
- [ ] Rôle de Damn Nocturne après le prologue : boss final à la place d'Edgar Halloway, monstre récurrent qui revient aux portes 25, 50 et 75, ou présence rare qui rôde dans tout l'hôtel ?
