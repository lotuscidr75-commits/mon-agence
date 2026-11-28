--[[
	PROLOGUE — « L'arrivée »

	1. Le joueur entre dans l'hôtel et emprunte un long couloir jusqu'à l'ascenseur.
	2. Une fois le groupe dans la cabine, les portes se referment et l'ascenseur monte.
	3. Arrivée à l'étage 1 : les joueurs sortent, l'ascenseur se casse et chute.
	4. Silence… les lumières vacillent, une porte de chambre s'ouvre à la volée.
	5. Damn Nocturne surgit et attrape un joueur par le col : long « GRRRR » assourdissant.
	6. Écran noir : fin du prologue. Les joueurs se réveillent dans la chambre 001 (chapitre 1).

	Dans Roblox Studio, créez un dossier Workspace > "Prologue" contenant :
	  • "Elevator" : Model de la cabine, avec une PrimaryPart. Il contient :
	      "ElevatorZone" : Part invisible (CanCollide off) qui remplit l'intérieur de la cabine
	      "DoorLeft", "DoorRight" : les deux portes coulissantes, construites FERMÉES,
	                                Anchored, non soudées à la cabine.
	                                Elles s'ouvrent le long de leur axe X (largeur).
	                                Si une porte part du mauvais côté, ajoutez-lui
	                                l'attribut SlideDirection = 1 ou -1.
	      Facultatif : des ParticleEmitter (étincelles) désactivés, allumés quand il casse.
	  • "Floor1Target"  : Part invisible = position de la PrimaryPart de la cabine à l'étage 1
	  • "Floor1Landing" : Part invisible sur le palier de l'étage 1, devant l'ascenseur
	  • "MonsterDoor"   : la porte de la chambre du monstre (Model avec "Panel" et "Hinge",
	                      SANS le tag "Door")
	  • "MonsterSpawn"  : Part invisible dans cette chambre, où apparaît le monstre
	  • "Chapter1Spawn" : Part invisible dans la chambre 001, où l'on se réveille

	Et le monstre : ServerStorage > Monsters > DamnNocturne
	(Model avec PrimaryPart, Parts Anchored et CanCollide off, face avant = LookVector).
	Ajoutez-lui une Attachment ou une Part nommée "Face" au niveau du visage :
	c'est là que la caméra regarde pendant l'attaque.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local SoundUtil = require(Shared.SoundUtil)
local Util = require(script.Parent.Util)
local GameState = require(script.Parent.GameState)

local cfg = Config.Prologue
local Sounds = Config.Sounds
local Cinematic = Remotes.get("Cinematic")
local Flicker = Remotes.get("Flicker")
local Shake = Remotes.get("Shake")

local folder = workspace:FindFirstChild("Prologue")
if not folder then
	warn("[TSN] Pas de dossier Workspace > Prologue : le prologue est ignoré.")
	GameState.Chapter = 1
	return
end

local function need(parent: Instance, name: string): any
	local found = parent:FindFirstChild(name, true)
	if not found then
		error(`[TSN] Prologue : il manque "{name}" dans {parent:GetFullName()}`)
	end
	return found
end

local elevator: Model = need(folder, "Elevator")
local zone: BasePart = need(elevator, "ElevatorZone")
local doorLeft: BasePart = need(elevator, "DoorLeft")
local doorRight: BasePart = need(elevator, "DoorRight")
local floor1Target: BasePart = need(folder, "Floor1Target")
local floor1Landing: BasePart = need(folder, "Floor1Landing")
local monsterDoor: Model = need(folder, "MonsterDoor")
local monsterSpawn: BasePart = need(folder, "MonsterSpawn")
local chapter1Spawn: BasePart = need(folder, "Chapter1Spawn")

local monstersFolder = ServerStorage:FindFirstChild("Monsters")
local monsterTemplate = monstersFolder and monstersFolder:FindFirstChild(cfg.MonsterName)
if not monsterTemplate then
	error(`[TSN] Modèle introuvable : ServerStorage > Monsters > {cfg.MonsterName}`)
end
if not elevator.PrimaryPart then
	error("[TSN] Le Model Elevator doit avoir une PrimaryPart")
end

---------------------------------------------------------------------
-- Portes de l'ascenseur
---------------------------------------------------------------------
type ElevatorDoor = { part: BasePart, dir: number, closed: CFrame }

local doors: { ElevatorDoor } = {
	{ part = doorLeft, dir = doorLeft:GetAttribute("SlideDirection") or -1, closed = CFrame.identity },
	{ part = doorRight, dir = doorRight:GetAttribute("SlideDirection") or 1, closed = CFrame.identity },
}
for _, door in doors do
	door.closed = elevator:GetPivot():ToObjectSpace(door.part.CFrame)
end

local function doorCFrame(door: ElevatorDoor, open: boolean): CFrame
	local cf = elevator:GetPivot() * door.closed
	if open then
		cf = cf * CFrame.new(door.dir * door.part.Size.X * 0.95, 0, 0)
	end
	return cf
end

local function setDoors(open: boolean, duration: number)
	for _, door in doors do
		TweenService:Create(
			door.part,
			TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{ CFrame = doorCFrame(door, open) }
		):Play()
	end
	task.wait(duration)
end

-- Au début, l'ascenseur attend portes ouvertes.
for _, door in doors do
	door.part.CFrame = doorCFrame(door, true)
end

---------------------------------------------------------------------
-- Étapes
---------------------------------------------------------------------
local function livingInZone()
	local inside, outside = {}, {}
	for _, l in Util.getLiving() do
		if Util.isInsidePart(zone, l.hrp.Position) then
			table.insert(inside, l)
		else
			table.insert(outside, l)
		end
	end
	return inside, outside
end

-- Attend que tout le groupe soit dans la cabine (ou que le délai expire).
local function waitForGroup()
	local firstEntered: number? = nil
	while true do
		local inside, outside = livingInZone()
		if #inside > 0 then
			firstEntered = firstEntered or os.clock()
			if #outside == 0 then
				task.wait(1.5) -- petite pause avant que les portes se ferment
				return
			end
			if os.clock() - (firstEntered :: number) >= cfg.ElevatorWaitForGroup then
				return
			end
		else
			firstEntered = nil
		end
		task.wait(0.25)
	end
end

local function rideUp()
	-- Les retardataires sont ramenés dans la cabine.
	local _, outside = livingInZone()
	for _, l in outside do
		l.character:PivotTo(zone.CFrame)
	end

	SoundUtil.play(Sounds.ElevatorDoor, elevator.PrimaryPart)
	setDoors(false, cfg.DoorCloseTime)

	local hum = SoundUtil.play(Sounds.ElevatorHum, elevator.PrimaryPart, { Looped = true })
	Cinematic:FireAllClients("ElevatorRide", cfg.RideTime)
	task.wait(cfg.RideTime)

	-- Portes fermées : on déplace la cabine et ses passagers d'un coup,
	-- le joueur ne voit rien et a l'impression d'être monté.
	local oldPivot = elevator:GetPivot()
	local passengers = {}
	for _, l in Util.getLiving() do
		table.insert(passengers, { character = l.character, offset = oldPivot:ToObjectSpace(l.character:GetPivot()) })
	end
	elevator:PivotTo(floor1Target.CFrame)
	for _, p in passengers do
		p.character:PivotTo(floor1Target.CFrame * p.offset)
	end

	if hum then
		hum:Destroy()
	end
	SoundUtil.play(Sounds.ElevatorDing, elevator.PrimaryPart, { Volume = 1.5 })
	task.wait(0.6)
	SoundUtil.play(Sounds.ElevatorDoor, elevator.PrimaryPart)
	setDoors(true, cfg.DoorCloseTime)
end

local function waitForExitThenBreak()
	local start = os.clock()
	while os.clock() - start < cfg.ExitTimeout do
		local inside = livingInZone()
		if #inside == 0 then
			break
		end
		task.wait(0.25)
	end
	-- Ceux qui traînent sont poussés sur le palier.
	local inside = livingInZone()
	for _, l in inside do
		l.character:PivotTo(floor1Landing.CFrame + Vector3.new(0, 3, 0))
	end

	task.wait(1)
	SoundUtil.play(Sounds.ElevatorBreak, elevator.PrimaryPart, { Volume = 2 })
	for _, item in elevator:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			item.Enabled = true
		end
	end
	Shake:FireAllClients(0.8, 1.2)
	setDoors(false, 0.25)
	task.wait(0.6)

	local fall = Util.tweenPivot(
		elevator,
		elevator:GetPivot() * CFrame.new(0, -cfg.FallDistance, 0),
		TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	)
	fall.Completed:Wait()
	SoundUtil.play(Sounds.ElevatorCrash, workspace, { Volume = 1.5 })
	Shake:FireAllClients(0.5, 0.6)
end

local function monsterAttack()
	task.wait(cfg.SilenceBeforeMonster)

	-- Les lumières vacillent, un grognement derrière la porte…
	SoundUtil.play(Sounds.NocturneGrowlShort, monsterSpawn, { Volume = 1.5 })
	Flicker:FireAllClients(cfg.FlickerTime)
	task.wait(cfg.FlickerTime * 0.5)

	-- …la porte s'ouvre à la volée.
	Util.swingOpen(monsterDoor, 110, 0.15)
	SoundUtil.play(Sounds.DoorSlam, monsterDoor:FindFirstChild("Panel") or monsterSpawn, { Volume = 2 })
	Shake:FireAllClients(0.4, 0.4)

	local monster = (monsterTemplate :: Model):Clone()
	monster:PivotTo(monsterSpawn.CFrame)
	monster.Parent = workspace

	-- Il fonce sur le joueur le plus proche.
	local function nearest()
		local best, bestDistance = nil, math.huge
		local from = monster:GetPivot().Position
		for _, l in Util.getLiving() do
			local d = (l.hrp.Position - from).Magnitude
			if d < bestDistance then
				best, bestDistance = l, d
			end
		end
		return best
	end

	local victim = nearest()
	local start = os.clock()
	while victim do
		local dt = RunService.Heartbeat:Wait()
		if not victim.hrp.Parent or victim.humanoid.Health <= 0 then
			victim = nearest()
			continue
		end
		local monsterPos = monster:GetPivot().Position
		local target = Vector3.new(victim.hrp.Position.X, monsterPos.Y, victim.hrp.Position.Z)
		local delta = target - monsterPos
		local distance = delta.Magnitude
		if distance <= cfg.GrabDistance or os.clock() - start > cfg.ChaseTimeout then
			break
		end
		local step = math.min(cfg.MonsterSpeed * dt, distance)
		local newPos = monsterPos + delta.Unit * step
		monster:PivotTo(CFrame.lookAt(newPos, newPos + delta.Unit))
	end

	if not victim then
		monster:Destroy()
		return
	end

	-- L'attrape par le col : tout le monde est figé.
	for _, l in Util.getLiving() do
		l.hrp.Anchored = true
	end

	local hrp = victim.hrp
	local toMonster = (monster:GetPivot().Position - hrp.Position) * Vector3.new(1, 0, 1)
	if toMonster.Magnitude < 0.1 then
		toMonster = hrp.CFrame.LookVector
	end
	local dir = toMonster.Unit

	local lifted = hrp.Position + Vector3.new(0, cfg.LiftHeight, 0)
	victim.character:PivotTo(CFrame.lookAt(lifted, lifted + dir))
	local monsterPos = Vector3.new(hrp.Position.X, monster:GetPivot().Position.Y, hrp.Position.Z) + dir * cfg.GrabDistance
	monster:PivotTo(CFrame.lookAt(monsterPos, monsterPos - dir))

	Cinematic:FireAllClients("Grab", monster, victim.player, cfg.GrowlDuration)
	SoundUtil.play(Sounds.NocturneGrowl, workspace, { Volume = 3 })
	task.wait(cfg.GrowlDuration)

	-- Noir : fin du prologue.
	Cinematic:FireAllClients("ChapterEnd", "prologue_end")
	task.wait(cfg.EndScreenTime)
	monster:Destroy()
end

local function startChapter1()
	GameState.Chapter = 1
	for _, l in Util.getLiving() do
		l.character:PivotTo(chapter1Spawn.CFrame + Vector3.new(0, 3, 0))
		l.hrp.Anchored = false
	end
	Cinematic:FireAllClients("ChapterStart", "chapter1_title")
end

-- Après le prologue, ceux qui arrivent ou réapparaissent vont au chapitre 1.
local function onCharacter(character: Model)
	if GameState.Chapter >= 1 then
		task.defer(function()
			character:PivotTo(chapter1Spawn.CFrame + Vector3.new(0, 3, 0))
		end)
	end
end
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(onCharacter)
end)
for _, player in Players:GetPlayers() do
	player.CharacterAdded:Connect(onCharacter)
end

---------------------------------------------------------------------
-- Déroulé
---------------------------------------------------------------------
waitForGroup()
rideUp()
waitForExitThenBreak()
monsterAttack()
startChapter1()
