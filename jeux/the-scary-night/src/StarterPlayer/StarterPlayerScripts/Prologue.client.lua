--[[
	CINÉMATIQUES DU PROLOGUE (côté joueur)
	  • ElevatorRide : la cabine vibre, l'indicateur passe de RDC à ÉTAGE 1.
	  • Grab         : Damn Nocturne attrape un joueur. La victime le voit face à face ;
	                   les autres regardent la scène. Commandes bloquées, gros tremblement.
	  • ChapterEnd   : écran noir et titre « FIN DU PROLOGUE ».
	  • ChapterStart : titre « CHAPITRE 1 », retour de l'image et des commandes.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local Strings = require(Shared.Strings)
local ClientFX = require(Shared.ClientFX)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local lang = Strings.lang(player.LocaleId)

local RENDER_CINEMATIC = "TSN_Cinematic"

---------------------------------------------------------------------
-- Bloquer / débloquer les commandes du joueur
---------------------------------------------------------------------
local controls = nil
local function setControls(enabled: boolean)
	if not controls then
		local ok, playerModule = pcall(function()
			return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
		end)
		if ok and playerModule then
			controls = playerModule:GetControls()
		end
	end
	if controls then
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end
end

local cinematicRunning = false
local function stopCinematic()
	if cinematicRunning then
		RunService:UnbindFromRenderStep(RENDER_CINEMATIC)
		cinematicRunning = false
	end
end

local function getFocus(monster: Model): Vector3
	local face = monster:FindFirstChild("Face", true)
	if face and face:IsA("Attachment") then
		return face.WorldPosition
	elseif face and face:IsA("BasePart") then
		return face.Position
	end
	return monster:GetPivot().Position + Vector3.new(0, 2, 0)
end

---------------------------------------------------------------------
-- Cinématiques
---------------------------------------------------------------------
local handlers = {}

function handlers.ElevatorRide(duration: number)
	ClientFX.shake(0.2, duration)
	ClientFX.showBanner(Strings.get("floor_lobby", lang) .. "  ▲", duration * 0.5)
	task.delay(duration * 0.5, function()
		ClientFX.showBanner("▲  " .. Strings.get("floor_1", lang), duration * 0.5)
	end)
end

function handlers.Grab(monster: Model?, victim: Player, duration: number)
	setControls(false)
	if not monster then
		return
	end

	local isVictim = victim == player
	if isVictim then
		ClientFX.setOwnCharacterVisible(false) -- vue à la première personne
	end

	local startCFrame = camera.CFrame
	local startTime = os.clock()
	camera.CameraType = Enum.CameraType.Scriptable
	stopCinematic()
	cinematicRunning = true

	RunService:BindToRenderStep(RENDER_CINEMATIC, Enum.RenderPriority.Camera.Value, function()
		if not monster.Parent then
			return
		end
		local eye = startCFrame.Position
		if isVictim then
			local character = player.Character
			local head = character and character:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				eye = head.Position
			end
		end
		local goal = CFrame.lookAt(eye, getFocus(monster))
		local alpha = math.clamp((os.clock() - startTime) / 0.25, 0, 1)
		camera.CFrame = startCFrame:Lerp(goal, alpha)
	end)

	ClientFX.shake(if isVictim then 1.3 else 0.7, duration)
end

function handlers.ChapterEnd(titleKey: string)
	ClientFX.fade(1, 0.5)
	task.wait(0.8)
	ClientFX.showTitle(Strings.get(titleKey, lang), 2.8)
end

function handlers.ChapterStart(titleKey: string)
	stopCinematic()
	ClientFX.setOwnCharacterVisible(true)
	camera.CameraType = Enum.CameraType.Custom
	setControls(true)
	ClientFX.showTitle(Strings.get(titleKey, lang), 3)
	task.wait(1.5)
	ClientFX.fade(0, 1.5)
end

Remotes.get("Cinematic").OnClientEvent:Connect(function(name: string, ...)
	local handler = handlers[name]
	if handler then
		task.spawn(handler, ...)
	end
end)
