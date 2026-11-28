--[[
	LE MAJORDOME — monstre « chargeur »

	Signe d'alerte : une sonnette de réception, puis les lumières vacillent.
	Ensuite il traverse les salles à toute vitesse. Tout joueur visible
	et non caché à portée est attrapé. Seule solution : se cacher.

	Dans Roblox Studio :
	  • Le modèle : ServerStorage > Monsters > Majordome
	    (Model avec une PrimaryPart, toutes les Parts Anchored et CanCollide off).
	  • Son trajet : des Parts invisibles avec le tag "MonsterNode", posées au milieu
	    de chaque salle, à hauteur du monstre. Attributs :
	      Room (number)  : numéro de la salle (la salle 3 est derrière la porte 3)
	      Order (number) : facultatif, ordre des points dans une même salle (1, 2, 3…)
	  • Les lumières qui vacillent : tag "HotelLight" (voir Effects.client.lua).
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local SoundUtil = require(Shared.SoundUtil)
local Util = require(script.Parent.Util)
local GameState = require(script.Parent.GameState)

local cfg = Config.Majordome
local Flicker = Remotes.get("Flicker")

local busy = false
local lastSpawnDoor = -math.huge

local function getTemplate(): Model?
	local monsters = ServerStorage:FindFirstChild("Monsters")
	local template = monsters and monsters:FindFirstChild(cfg.ModelName)
	if template and template:IsA("Model") then
		return template
	end
	warn(`[TSN] Modèle introuvable : ServerStorage > Monsters > {cfg.ModelName}`)
	return nil
end

-- Les points du trajet autour de la dernière porte ouverte, dans l'ordre.
local function collectPath(): { BasePart }
	local latest = GameState.LatestDoor
	local minRoom, maxRoom = latest - cfg.RoomsBehind, latest + cfg.RoomsAhead
	local nodes = {}
	for _, node in CollectionService:GetTagged("MonsterNode") do
		local room = node:GetAttribute("Room")
		if node:IsA("BasePart") and type(room) == "number" and room >= minRoom and room <= maxRoom then
			table.insert(nodes, node)
		end
	end
	table.sort(nodes, function(a, b)
		local ra, rb = a:GetAttribute("Room"), b:GetAttribute("Room")
		if ra ~= rb then
			return ra < rb
		end
		return (a:GetAttribute("Order") or 0) < (b:GetAttribute("Order") or 0)
	end)
	return nodes
end

-- Attrape les joueurs visibles, non cachés et à portée.
local function killCheck(monster: Model, position: Vector3)
	local living = Util.getLiving()
	local exclude: { Instance } = { monster }
	for _, l in living do
		table.insert(exclude, l.character)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude

	for _, l in living do
		if not l.player:GetAttribute("Hidden") then
			local offset = l.hrp.Position - position
			if offset.Magnitude <= cfg.KillRadius then
				-- Un mur entre le monstre et le joueur le protège.
				local hit = workspace:Raycast(position, offset, params)
				if not hit then
					l.humanoid.Health = 0
				end
			end
		end
	end
end

local function runCharge()
	busy = true

	local template = getTemplate()
	local path = collectPath()
	if not template or #path < 2 then
		if template then
			warn("[TSN] Majordome : pas assez de MonsterNode autour de la porte " .. GameState.LatestDoor)
		end
		busy = false
		return
	end

	-- Alerte
	SoundUtil.play(Config.Sounds.ServiceBell, workspace, { Volume = 1.5 })
	Flicker:FireAllClients(cfg.WarningTime)
	task.wait(cfg.WarningTime)

	-- Passage
	local monster = template:Clone()
	monster:PivotTo(path[1].CFrame)
	monster.Parent = workspace
	local rushSound = SoundUtil.play(Config.Sounds.MajordomeRush, monster.PrimaryPart, { Volume = 2, Looped = true })

	for i = 2, #path do
		local from = monster:GetPivot().Position
		local to = path[i].Position
		local delta = to - from
		local distance = delta.Magnitude
		if distance > 0.1 then
			local direction = delta.Unit
			local duration = distance / cfg.Speed
			local elapsed = 0
			while elapsed < duration do
				elapsed += RunService.Heartbeat:Wait()
				local position = from:Lerp(to, math.min(elapsed / duration, 1))
				monster:PivotTo(CFrame.lookAt(position, position + direction))
				killCheck(monster, position)
			end
		end
	end

	if rushSound then
		rushSound:Destroy()
	end
	monster:Destroy()
	busy = false
end

GameState.DoorOpened:Connect(function(doorNumber)
	if busy then
		return
	end
	if not cfg.DebugAlwaysSpawn then
		if doorNumber < cfg.FirstDoor or doorNumber - lastSpawnDoor < cfg.MinGap then
			return
		end
		if math.random() > cfg.Chance then
			return
		end
	end
	lastSpawnDoor = doorNumber
	task.spawn(runCharge)
end)
