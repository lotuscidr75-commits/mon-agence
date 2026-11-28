--[[
	Petits outils partagés par les scripts serveur.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Strings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Strings"))

local Util = {}

export type Living = {
	player: Player,
	character: Model,
	hrp: BasePart,
	humanoid: Humanoid,
}

-- Les joueurs vivants, avec leur personnage.
function Util.getLiving(): { Living }
	local list = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			local hrp = character:FindFirstChild("HumanoidRootPart")
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if hrp and humanoid and humanoid.Health > 0 then
				table.insert(list, { player = player, character = character, hrp = hrp, humanoid = humanoid })
			end
		end
	end
	return list
end

-- Vrai si la position est à l'intérieur de la boîte formée par une Part.
function Util.isInsidePart(part: BasePart, position: Vector3): boolean
	local p = part.CFrame:PointToObjectSpace(position)
	local half = part.Size / 2
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

-- La Part (ou Attachment) sur laquelle placer une invite d'interaction.
function Util.getPromptParent(instance: Instance): Instance?
	if instance:IsA("BasePart") or instance:IsA("Attachment") then
		return instance
	end
	if instance:IsA("Model") then
		return instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

--[[
	Crée une invite « Appuyez sur E ».
	Les textes sont traduits par chaque joueur (voir Effects.client.lua) ;
	l'anglais sert de texte par défaut.
	texts = { action = "prompt_open", object = "door_number", arg = "003" }
]]
function Util.makePrompt(parent: Instance, texts: { action: string, object: string?, arg: string? }): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = Strings.get(texts.action, "en")
	prompt.ObjectText = if texts.object then Strings.get(texts.object, "en", texts.arg or "") else ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("TextKey", texts.action)
	if texts.object then
		prompt:SetAttribute("ObjectKey", texts.object)
		prompt:SetAttribute("ObjectArg", texts.arg or "")
	end
	prompt.Parent = parent
	return prompt
end

--[[
	Fait pivoter une porte autour de sa charnière.
	La porte est un Model qui contient :
	  - "Panel" : le battant (Part ancrée)
	  - "Hinge" : une petite Part ancrée placée sur l'axe de la charnière
	Les décorations (poignée…) doivent être soudées au Panel et non ancrées.
]]
function Util.swingOpen(door: Instance, angleDegrees: number, duration: number): boolean
	local panel = door:FindFirstChild("Panel")
	local hinge = door:FindFirstChild("Hinge")
	if not (panel and panel:IsA("BasePart") and hinge and hinge:IsA("BasePart")) then
		warn(`[TSN] {door:GetFullName()} : il manque "Panel" ou "Hinge"`)
		return false
	end

	local offset = hinge.CFrame:ToObjectSpace(panel.CFrame)
	local goal = hinge.CFrame * CFrame.Angles(0, math.rad(angleDegrees), 0) * offset
	panel.CanCollide = false
	TweenService:Create(panel, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = goal })
		:Play()
	return true
end

-- Déplace un Model entier en douceur (TweenService ne sait pas le faire seul).
function Util.tweenPivot(model: Model, goal: CFrame, info: TweenInfo): Tween
	local value = Instance.new("CFrameValue")
	value.Value = model:GetPivot()
	local connection = value.Changed:Connect(function(cf)
		model:PivotTo(cf)
	end)
	local tween = TweenService:Create(value, info, { Value = goal })
	tween.Completed:Once(function()
		connection:Disconnect()
		value:Destroy()
	end)
	tween:Play()
	return tween
end

-- Les numéros de clé sont toujours comparés sous forme "003".
function Util.normalizeKeyId(value: any): string?
	if value == nil or value == "" then
		return nil
	end
	if type(value) == "number" then
		return string.format("%03d", value)
	end
	return tostring(value)
end

return Util
