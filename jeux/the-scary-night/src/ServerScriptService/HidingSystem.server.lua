--[[
	ARMOIRES ET CACHETTES

	Dans Roblox Studio :
	  • Une cachette = un Model avec le tag "Wardrobe", qui contient :
	      "HidePoint" : Part invisible (Transparency 1, CanCollide off, Anchored),
	                    placée à l'intérieur, à hauteur de poitrine (~3 studs du sol).
	                    Sa face avant (LookVector) doit regarder vers les portes de l'armoire :
	                    c'est la direction de la caméra quand on est caché.
	      "ExitPoint" : facultatif. Part invisible devant l'armoire, où le joueur ressort.
	                    Sinon il ressort 4 studs devant le HidePoint.

	Fonctionnement : le joueur caché a l'attribut "Hidden" = true (lu par les monstres).
	Au bout de Config.Hiding.MaxTime secondes, il doit retenir son souffle
	régulièrement, sinon il est expulsé.
]]

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local SoundUtil = require(Shared.SoundUtil)
local Util = require(script.Parent.Util)

local cfg = Config.Hiding
local HideState = Remotes.get("HideState")
local BreathCheck = Remotes.get("BreathCheck")
local BreathResponse = Remotes.get("BreathResponse")
local ExitHide = Remotes.get("ExitHide")
local Notify = Remotes.get("Notify")

type HideInfo = {
	wardrobe: Instance,
	hidePoint: BasePart,
	nextCheck: number,
	token: string?,
	deadline: number?,
}

local hiding: { [Player]: HideInfo } = {}

local function getAliveRoot(player: Player): (Model?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if hrp and humanoid and humanoid.Health > 0 then
		return character, hrp :: BasePart
	end
	return nil, nil
end

local function exitHiding(player: Player, reasonKey: string?)
	local info = hiding[player]
	if not info then
		return
	end
	hiding[player] = nil

	info.wardrobe:SetAttribute("Occupant", nil)
	info.wardrobe:SetAttribute("LastUsed", os.clock())
	player:SetAttribute("Hidden", false)

	local character, hrp = getAliveRoot(player)
	if character and hrp then
		local exitPoint = info.wardrobe:FindFirstChild("ExitPoint", true)
		local target = if exitPoint and exitPoint:IsA("BasePart")
			then exitPoint.CFrame
			else info.hidePoint.CFrame * CFrame.new(0, 0, -4)
		character:PivotTo(target)
		hrp.Anchored = false
	end

	SoundUtil.play(Config.Sounds.WardrobeOpen, info.hidePoint)
	HideState:FireClient(player, false)
	if reasonKey then
		Notify:FireClient(player, reasonKey)
	end
end

local function enterHiding(player: Player, wardrobe: Instance, hidePoint: BasePart)
	if hiding[player] then
		return
	end
	local character, hrp = getAliveRoot(player)
	if not (character and hrp) then
		return
	end
	if wardrobe:GetAttribute("Occupant") then
		Notify:FireClient(player, "wardrobe_busy")
		return
	end
	local lastUsed = wardrobe:GetAttribute("LastUsed")
	if type(lastUsed) == "number" and os.clock() - lastUsed < cfg.ReuseCooldown then
		Notify:FireClient(player, "wardrobe_creak")
		return
	end

	wardrobe:SetAttribute("Occupant", player.UserId)
	player:SetAttribute("Hidden", true)
	hiding[player] = {
		wardrobe = wardrobe,
		hidePoint = hidePoint,
		nextCheck = os.clock() + cfg.MaxTime,
	}

	hrp.Anchored = true
	character:PivotTo(hidePoint.CFrame)
	SoundUtil.play(Config.Sounds.WardrobeOpen, hidePoint)
	HideState:FireClient(player, true, hidePoint.CFrame)
end

local function setupWardrobe(wardrobe: Instance)
	local hidePoint = wardrobe:FindFirstChild("HidePoint", true)
	if not (hidePoint and hidePoint:IsA("BasePart")) then
		warn(`[TSN] Armoire mal configurée : {wardrobe:GetFullName()} (il manque "HidePoint")`)
		return
	end
	local prompt = Util.makePrompt(hidePoint, { action = "prompt_hide" })
	prompt.Triggered:Connect(function(player)
		enterHiding(player, wardrobe, hidePoint)
	end)
end

for _, wardrobe in CollectionService:GetTagged("Wardrobe") do
	setupWardrobe(wardrobe)
end
CollectionService:GetInstanceAddedSignal("Wardrobe"):Connect(setupWardrobe)

-- Tests de souffle
RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for player, info in hiding do
		if info.token then
			if info.deadline and now > info.deadline then
				exitHiding(player, "ejected")
			end
		elseif now >= info.nextCheck then
			info.token = HttpService:GenerateGUID(false)
			info.deadline = now + cfg.BreathWindow + 0.75 -- marge pour la latence réseau
			BreathCheck:FireClient(player, info.token, cfg.BreathWindow)
		end
	end
end)

BreathResponse.OnServerEvent:Connect(function(player, token, success)
	local info = hiding[player]
	if not info or info.token ~= token then
		return
	end
	if success == true then
		info.token = nil
		info.deadline = nil
		info.nextCheck = os.clock() + cfg.BreathInterval
	else
		exitHiding(player, "ejected")
	end
end)

ExitHide.OnServerEvent:Connect(function(player)
	exitHiding(player)
end)

-- Nettoyage : mort ou départ du joueur
local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.Died:Connect(function()
			exitHiding(player)
		end)
	end
end

local function onPlayer(player: Player)
	player:SetAttribute("Hidden", false)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		onCharacter(player, player.Character)
	end
end

for _, player in Players:GetPlayers() do
	onPlayer(player)
end
Players.PlayerAdded:Connect(onPlayer)

Players.PlayerRemoving:Connect(function(player)
	local info = hiding[player]
	if info then
		hiding[player] = nil
		info.wardrobe:SetAttribute("Occupant", nil)
	end
end)
