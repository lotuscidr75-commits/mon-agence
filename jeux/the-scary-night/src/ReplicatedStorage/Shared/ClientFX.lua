--[[
	Effets côté joueur : écran noir, titres, messages, tremblement de caméra.
	Utilisé uniquement par les scripts joueurs (LocalScripts).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local GOLD = Color3.fromRGB(212, 175, 55)
local IVORY = Color3.fromRGB(245, 235, 210)

local ClientFX = {}

---------------------------------------------------------------------
-- Interface
---------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "TheScaryNightUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")
ClientFX.gui = gui

local fadeFrame = Instance.new("Frame")
fadeFrame.Name = "Fade"
fadeFrame.Size = UDim2.fromScale(1, 1)
fadeFrame.BackgroundColor3 = Color3.new(0, 0, 0)
fadeFrame.BackgroundTransparency = 1
fadeFrame.BorderSizePixel = 0
fadeFrame.ZIndex = 10
fadeFrame.Parent = gui

local function makeLabel(name: string, position: UDim2, size: UDim2, font: Enum.Font, color: Color3, zIndex: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = font
	label.TextColor3 = color
	label.TextScaled = true
	label.TextTransparency = 1
	label.TextStrokeTransparency = 1
	label.Text = ""
	label.ZIndex = zIndex
	label.Parent = gui
	return label
end

local title = makeLabel("Title", UDim2.fromScale(0.5, 0.45), UDim2.fromScale(0.8, 0.2), Enum.Font.Bodoni, GOLD, 11)
local banner = makeLabel("Banner", UDim2.fromScale(0.5, 0.08), UDim2.fromScale(0.4, 0.06), Enum.Font.Bodoni, GOLD, 5)
local toast = makeLabel("Toast", UDim2.fromScale(0.5, 0.85), UDim2.fromScale(0.6, 0.045), Enum.Font.GothamMedium, IVORY, 5)

local function tween(instance: Instance, duration: number, goal: { [string]: any })
	local t = TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

-- Affiche un texte puis le cache après "duration" secondes.
-- Un nouvel affichage remplace le précédent sans être coupé par lui.
local showTokens: { [TextLabel]: number } = {}
local function showText(label: TextLabel, text: string, duration: number)
	local token = (showTokens[label] or 0) + 1
	showTokens[label] = token
	label.Text = text
	tween(label, 0.4, { TextTransparency = 0, TextStrokeTransparency = 0.6 })
	task.delay(duration, function()
		if showTokens[label] == token then
			tween(label, 0.6, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
end

-- amount : 1 = écran noir, 0 = écran visible
function ClientFX.fade(amount: number, duration: number)
	tween(fadeFrame, duration, { BackgroundTransparency = 1 - amount })
end

function ClientFX.showTitle(text: string, duration: number)
	showText(title, text, duration)
end

function ClientFX.showBanner(text: string, duration: number)
	showText(banner, text, duration)
end

function ClientFX.toast(text: string, duration: number?)
	showText(toast, text, duration or 3)
end

---------------------------------------------------------------------
-- Tremblement de caméra
-- Fonctionne avec la caméra normale comme avec une caméra de cinématique :
-- le décalage est retiré juste avant la mise à jour de la caméra,
-- puis réappliqué juste après.
---------------------------------------------------------------------
local shakeEnd = 0
local shakeDuration = 1
local shakeIntensity = 0
local lastOffset = CFrame.identity

RunService:BindToRenderStep("TSN_ShakeUndo", Enum.RenderPriority.Camera.Value - 1, function()
	if lastOffset ~= CFrame.identity then
		camera.CFrame = camera.CFrame * lastOffset:Inverse()
		lastOffset = CFrame.identity
	end
end)

RunService:BindToRenderStep("TSN_ShakeApply", Enum.RenderPriority.Camera.Value + 1, function()
	local now = os.clock()
	if now >= shakeEnd then
		return
	end
	local remaining = (shakeEnd - now) / shakeDuration
	local strength = shakeIntensity * (0.4 + 0.6 * remaining)
	lastOffset = CFrame.Angles(
		(math.random() - 0.5) * 0.06 * strength,
		(math.random() - 0.5) * 0.06 * strength,
		(math.random() - 0.5) * 0.04 * strength
	)
	camera.CFrame = camera.CFrame * lastOffset
end)

-- intensity : 0.2 = léger, 1 = fort
function ClientFX.shake(intensity: number, duration: number)
	shakeIntensity = math.max(intensity, if os.clock() < shakeEnd then shakeIntensity else 0)
	shakeDuration = math.max(duration, 0.05)
	shakeEnd = os.clock() + duration
end

---------------------------------------------------------------------
-- Afficher / cacher son propre personnage (vue à la première personne)
---------------------------------------------------------------------
function ClientFX.setOwnCharacterVisible(visible: boolean)
	local character = player.Character
	if not character then
		return
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") or part:IsA("Decal") then
			part.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

return ClientFX
