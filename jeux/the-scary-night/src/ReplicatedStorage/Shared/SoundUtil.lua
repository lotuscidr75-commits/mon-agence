--[[
	Joue un son sans planter si son identifiant n'est pas encore renseigné.
]]

local Debris = game:GetService("Debris")

local SoundUtil = {}

function SoundUtil.isValid(id: string?): boolean
	return type(id) == "string" and id ~= "" and id ~= "rbxassetid://0"
end

--[[
	parent : une Part pour un son en 3D (qu'on entend de près),
	         ou workspace / nil pour un son entendu partout.
	options : { Volume = 1, Looped = false }
]]
function SoundUtil.play(id: string?, parent: Instance?, options: { Volume: number?, Looped: boolean? }?): Sound?
	if not SoundUtil.isValid(id) then
		return nil
	end

	local opts = options or {}
	local sound = Instance.new("Sound")
	sound.SoundId = id :: string
	sound.Volume = opts.Volume or 1
	sound.Looped = opts.Looped or false
	sound.Parent = parent or workspace
	sound:Play()

	if not sound.Looped then
		sound.Ended:Once(function()
			sound:Destroy()
		end)
		Debris:AddItem(sound, 60) -- sécurité si le son ne se charge pas
	end

	return sound
end

return SoundUtil
