--[[
	CACHETTE (côté joueur)
	  • Caméra à l'intérieur de l'armoire, qui « respire » légèrement.
	  • Sortir : touche E, bouton X de la manette ou bouton à l'écran sur mobile.
	  • Test de souffle : appuyer sur Espace (A à la manette, bouton sur mobile)
	    avant que la barre soit vide.
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local SoundUtil = require(Shared.SoundUtil)
local Strings = require(Shared.Strings)
local ClientFX = require(Shared.ClientFX)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local lang = Strings.lang(player.LocaleId)

local HideState = Remotes.get("HideState")
local BreathCheck = Remotes.get("BreathCheck")
local BreathResponse = Remotes.get("BreathResponse")
local ExitHide = Remotes.get("ExitHide")

local ACTION_EXIT = "TSN_ExitHide"
local ACTION_BREATH = "TSN_Breath"
local RENDER_HIDE = "TSN_HideCamera"

---------------------------------------------------------------------
-- Interface du test de souffle
---------------------------------------------------------------------
local breathFrame = Instance.new("Frame")
breathFrame.Name = "Breath"
breathFrame.AnchorPoint = Vector2.new(0.5, 0.5)
breathFrame.Position = UDim2.fromScale(0.5, 0.7)
breathFrame.Size = UDim2.fromScale(0.35, 0.09)
breathFrame.BackgroundTransparency = 1
breathFrame.Visible = false
breathFrame.Parent = ClientFX.gui

local breathLabel = Instance.new("TextLabel")
breathLabel.Size = UDim2.fromScale(1, 0.55)
breathLabel.BackgroundTransparency = 1
breathLabel.Font = Enum.Font.Bodoni
breathLabel.TextScaled = true
breathLabel.TextColor3 = Color3.fromRGB(212, 175, 55)
breathLabel.TextStrokeTransparency = 0.5
breathLabel.Text = Strings.get("breath_hold", lang) .. (if lang == "fr" then "  [Espace]" else "  [Space]")
breathLabel.Parent = breathFrame

local barBack = Instance.new("Frame")
barBack.Position = UDim2.fromScale(0, 0.7)
barBack.Size = UDim2.fromScale(1, 0.2)
barBack.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
barBack.BorderSizePixel = 0
barBack.Parent = breathFrame

local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(1, 1)
bar.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
bar.BorderSizePixel = 0
bar.Parent = barBack

---------------------------------------------------------------------
-- Entrer / sortir de la cachette
---------------------------------------------------------------------
local hidden = false
local currentToken: string? = nil

local function endBreathCheck()
	currentToken = nil
	ContextActionService:UnbindAction(ACTION_BREATH)
	breathFrame.Visible = false
end

local function onHidden(viewCFrame: CFrame)
	hidden = true
	ProximityPromptService.Enabled = false
	ClientFX.setOwnCharacterVisible(false)

	-- Caméra à hauteur des yeux, qui respire doucement.
	local eye = viewCFrame * CFrame.new(0, 1.5, 0)
	camera.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep(RENDER_HIDE, Enum.RenderPriority.Camera.Value, function()
		local t = os.clock()
		camera.CFrame = eye * CFrame.new(0, math.sin(t * 1.6) * 0.05, 0) * CFrame.Angles(0, math.sin(t * 0.7) * 0.01, 0)
	end)

	ContextActionService:BindAction(ACTION_EXIT, function(_, state)
		if state == Enum.UserInputState.Begin then
			ExitHide:FireServer()
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
	ContextActionService:SetTitle(ACTION_EXIT, Strings.get("hide_exit", lang))

	ClientFX.toast(Strings.get("hide_exit", lang) .. " [E]", 2)
end

local function onUnhidden()
	hidden = false
	endBreathCheck()
	RunService:UnbindFromRenderStep(RENDER_HIDE)
	ContextActionService:UnbindAction(ACTION_EXIT)
	camera.CameraType = Enum.CameraType.Custom
	ClientFX.setOwnCharacterVisible(true)
	ProximityPromptService.Enabled = true
end

HideState.OnClientEvent:Connect(function(isHidden: boolean, viewCFrame: CFrame?)
	if isHidden and viewCFrame then
		onHidden(viewCFrame)
	elseif hidden then
		onUnhidden()
	end
end)

---------------------------------------------------------------------
-- Test de souffle
---------------------------------------------------------------------
BreathCheck.OnClientEvent:Connect(function(token: string, window: number)
	if not hidden then
		return
	end
	currentToken = token

	local function answer(success: boolean)
		if currentToken ~= token then
			return
		end
		endBreathCheck()
		BreathResponse:FireServer(token, success)
	end

	SoundUtil.play(Config.Sounds.Heartbeat, workspace, { Volume = 1.2 })
	ClientFX.shake(0.15, window)

	breathFrame.Visible = true
	bar.Size = UDim2.fromScale(1, 1)
	TweenService:Create(bar, TweenInfo.new(window, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()

	ContextActionService:BindAction(ACTION_BREATH, function(_, state)
		if state == Enum.UserInputState.Begin then
			answer(true)
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	ContextActionService:SetTitle(ACTION_BREATH, Strings.get("breath_button", lang))

	task.delay(window, function()
		answer(false)
	end)
end)

-- Sécurité : si le personnage réapparaît, on remet la caméra normale.
player.CharacterAdded:Connect(function()
	if hidden then
		onUnhidden()
	end
end)
