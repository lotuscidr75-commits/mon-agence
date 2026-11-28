--[[
	EFFETS GÉNÉRAUX (côté joueur)
	  • Lumières qui vacillent : toutes les lumières (PointLight, SpotLight, SurfaceLight)
	    placées dans un objet avec le tag "HotelLight".
	  • Tremblements de caméra, messages à l'écran.
	  • Traduction des invites « Appuyez sur E » en français ou en anglais.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local Strings = require(Shared.Strings)
local ClientFX = require(Shared.ClientFX)

local player = Players.LocalPlayer
local lang = Strings.lang(player.LocaleId)

---------------------------------------------------------------------
-- Lumières qui vacillent
---------------------------------------------------------------------
local function collectLights(): { Light }
	local lights = {}
	for _, tagged in CollectionService:GetTagged("HotelLight") do
		if tagged:IsA("Light") then
			table.insert(lights, tagged)
		end
		for _, item in tagged:GetDescendants() do
			if item:IsA("Light") then
				table.insert(lights, item)
			end
		end
	end
	return lights
end

local flickerEnd = 0

Remotes.get("Flicker").OnClientEvent:Connect(function(duration: number)
	local alreadyRunning = os.clock() < flickerEnd
	flickerEnd = math.max(flickerEnd, os.clock() + duration)
	if alreadyRunning then
		return -- la boucle en cours est simplement prolongée
	end

	local lights = collectLights()
	for _, light in lights do
		if light:GetAttribute("TSN_On") == nil then
			light:SetAttribute("TSN_On", light.Enabled) -- état d'origine
		end
	end

	while os.clock() < flickerEnd do
		for _, light in lights do
			light.Enabled = light:GetAttribute("TSN_On") == true and math.random() > 0.45
		end
		task.wait(math.random(4, 14) / 100)
	end

	for _, light in lights do
		light.Enabled = light:GetAttribute("TSN_On") == true
	end
end)

---------------------------------------------------------------------
-- Tremblements et messages
---------------------------------------------------------------------
Remotes.get("Shake").OnClientEvent:Connect(function(intensity: number, duration: number)
	ClientFX.shake(intensity, duration)
end)

Remotes.get("Notify").OnClientEvent:Connect(function(key: string, ...)
	ClientFX.toast(Strings.get(key, lang, ...), 3)
end)

---------------------------------------------------------------------
-- Traduction des invites d'interaction
---------------------------------------------------------------------
local function localizePrompt(prompt: ProximityPrompt)
	local function apply()
		local actionKey = prompt:GetAttribute("TextKey")
		if type(actionKey) == "string" then
			prompt.ActionText = Strings.get(actionKey, lang)
		end
		local objectKey = prompt:GetAttribute("ObjectKey")
		if type(objectKey) == "string" then
			prompt.ObjectText = Strings.get(objectKey, lang, prompt:GetAttribute("ObjectArg") or "")
		end
	end
	apply()
	prompt.AttributeChanged:Connect(apply)
end

for _, item in workspace:GetDescendants() do
	if item:IsA("ProximityPrompt") then
		localizePrompt(item)
	end
end
workspace.DescendantAdded:Connect(function(item)
	if item:IsA("ProximityPrompt") then
		localizePrompt(item)
	end
end)
