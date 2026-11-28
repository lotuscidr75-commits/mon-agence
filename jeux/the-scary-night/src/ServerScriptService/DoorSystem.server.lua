--[[
	CLÉS ET PORTES

	Dans Roblox Studio :
	  • Une porte = un Model avec le tag "Door", qui contient "Panel" et "Hinge"
	    (voir Util.swingOpen). Attributs :
	      DoorNumber (number) : numéro de la porte, ex. 3
	      KeyId (string)      : facultatif. Si rempli, la porte est verrouillée
	                            et demande cette clé, ex. "003"
	      OpenAngle (number)  : facultatif, 90 par défaut (-90 pour l'autre sens)
	  • Une clé = une Part ou un Model avec le tag "Key". Attribut :
	      KeyId (string) : ex. "003"
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local SoundUtil = require(Shared.SoundUtil)
local Util = require(script.Parent.Util)
local GameState = require(script.Parent.GameState)

local Sounds = Config.Sounds
local Notify = Remotes.get("Notify")

local playerKeys: { [Player]: { [string]: boolean } } = {}

local function keysOf(player: Player)
	local keys = playerKeys[player]
	if not keys then
		keys = {}
		playerKeys[player] = keys
	end
	return keys
end

local function setupKey(key: Instance)
	local keyId = Util.normalizeKeyId(key:GetAttribute("KeyId"))
	local parent = Util.getPromptParent(key)
	if not keyId or not parent then
		warn(`[TSN] Clé mal configurée : {key:GetFullName()} (attribut KeyId ou Part manquant)`)
		return
	end

	local prompt = Util.makePrompt(parent, { action = "prompt_pickup", object = "key_object", arg = keyId })
	prompt.Triggered:Connect(function(player)
		if not key.Parent then
			return
		end
		keysOf(player)[keyId] = true
		local character = player.Character
		SoundUtil.play(Sounds.KeyPickup, character and character:FindFirstChild("HumanoidRootPart"))
		Notify:FireClient(player, "key_found", keyId)
		key:Destroy()
	end)
end

local function setupDoor(door: Instance)
	local panel = door:FindFirstChild("Panel")
	if not (panel and panel:IsA("BasePart")) then
		warn(`[TSN] Porte mal configurée : {door:GetFullName()} (il manque "Panel")`)
		return
	end

	local number = door:GetAttribute("DoorNumber")
	local label = if type(number) == "number" then string.format("%03d", number) else nil
	local prompt = Util.makePrompt(panel, {
		action = "prompt_open",
		object = if label then "door_number" else nil,
		arg = label,
	})

	prompt.Triggered:Connect(function(player)
		if door:GetAttribute("Open") then
			return
		end

		local keyId = Util.normalizeKeyId(door:GetAttribute("KeyId"))
		if keyId then
			local keys = keysOf(player)
			if not keys[keyId] then
				SoundUtil.play(Sounds.DoorLocked, panel)
				Notify:FireClient(player, "door_locked", keyId)
				return
			end
			keys[keyId] = nil
		end

		door:SetAttribute("Open", true)
		prompt.Enabled = false
		Util.swingOpen(door, door:GetAttribute("OpenAngle") or 90, 0.6)
		SoundUtil.play(Sounds.DoorOpen, panel)
		if type(number) == "number" then
			GameState.reportDoorOpened(number)
		end
	end)
end

for _, key in CollectionService:GetTagged("Key") do
	setupKey(key)
end
CollectionService:GetInstanceAddedSignal("Key"):Connect(setupKey)

for _, door in CollectionService:GetTagged("Door") do
	setupDoor(door)
end
CollectionService:GetInstanceAddedSignal("Door"):Connect(setupDoor)

Players.PlayerRemoving:Connect(function(player)
	playerKeys[player] = nil
end)
