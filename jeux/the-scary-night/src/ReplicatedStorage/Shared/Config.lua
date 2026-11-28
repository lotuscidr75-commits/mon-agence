--[[
	THE SCARY NIGHT — Réglages du jeu
	Tous les chiffres modifiables sont ici : pas besoin de toucher aux autres scripts.
]]

local Config = {}

-- Armoires et cachettes
Config.Hiding = {
	MaxTime = 15, -- secondes cachées avant le premier test de souffle
	BreathWindow = 1.5, -- secondes pour appuyer sur Espace pendant le test
	BreathInterval = 6, -- secondes entre deux tests de souffle ensuite
	ReuseCooldown = 30, -- une armoire ne peut pas resservir avant X secondes
}

-- Le Majordome (monstre « chargeur »)
Config.Majordome = {
	ModelName = "Majordome", -- nom du modèle dans ServerStorage > Monsters
	FirstDoor = 5, -- il n'apparaît pas avant cette porte
	Chance = 0.25, -- chance d'apparition à chaque porte ouverte (0.25 = 25 %)
	MinGap = 3, -- au moins X portes entre deux passages
	WarningTime = 4, -- secondes de lumières qui vacillent avant son arrivée
	Speed = 90, -- vitesse en studs par seconde
	KillRadius = 30, -- distance à laquelle il attrape un joueur visible
	RoomsBehind = 2, -- il part de X salles derrière la dernière porte ouverte
	RoomsAhead = 1, -- et va jusqu'à X salles devant
	DebugAlwaysSpawn = false, -- true = il apparaît à chaque porte (pour tester)
}

-- Le prologue : l'arrivée à l'hôtel
Config.Prologue = {
	MonsterName = "DamnNocturne", -- nom du modèle dans ServerStorage > Monsters
	ElevatorWaitForGroup = 8, -- secondes d'attente des autres joueurs devant l'ascenseur
	DoorCloseTime = 1.2, -- durée de fermeture des portes de l'ascenseur
	RideTime = 7, -- durée de la montée
	ExitTimeout = 15, -- secondes max pour sortir de l'ascenseur à l'étage 1
	FallDistance = 80, -- de combien de studs la cabine tombe quand elle casse
	SilenceBeforeMonster = 3, -- silence entre la chute de l'ascenseur et le monstre
	FlickerTime = 4, -- durée du clignotement des lumières
	MonsterSpeed = 34, -- vitesse de Damn Nocturne (un joueur marche à 16)
	ChaseTimeout = 6, -- secondes max de poursuite avant qu'il attrape quand même
	GrabDistance = 3.5, -- distance à laquelle il attrape le joueur
	LiftHeight = 1.5, -- de combien il soulève le joueur par le col
	GrowlDuration = 4, -- durée du « GRRRR » avant le noir
	EndScreenTime = 4, -- durée de l'écran « Fin du prologue »
}

--[[
	Sons : remplacez chaque "rbxassetid://0" par l'identifiant du son
	importé dans Roblox (voir SONS.md). Un son laissé à 0 est simplement ignoré.
]]
Config.Sounds = {
	-- Portes, clés, armoires
	DoorOpen = "rbxassetid://0",
	DoorLocked = "rbxassetid://0",
	DoorSlam = "rbxassetid://0",
	KeyPickup = "rbxassetid://0",
	WardrobeOpen = "rbxassetid://0",
	Heartbeat = "rbxassetid://0",

	-- Majordome
	ServiceBell = "rbxassetid://0",
	MajordomeRush = "rbxassetid://0",

	-- Ascenseur
	ElevatorDoor = "rbxassetid://0",
	ElevatorHum = "rbxassetid://0",
	ElevatorDing = "rbxassetid://0",
	ElevatorBreak = "rbxassetid://0",
	ElevatorCrash = "rbxassetid://0",

	-- Damn Nocturne
	NocturneGrowlShort = "rbxassetid://0",
	NocturneGrowl = "rbxassetid://0", -- le long « GRRRR » assourdissant
}

return Config
