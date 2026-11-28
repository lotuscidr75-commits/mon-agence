--[[
	État de la partie, partagé entre les scripts serveur.
]]

local GameState = {}

GameState.Chapter = 0 -- 0 = prologue, 1 = chapitre 1…
GameState.LatestDoor = 0 -- numéro de la dernière porte ouverte

local doorOpened = Instance.new("BindableEvent")
GameState.DoorOpened = doorOpened.Event -- se déclenche avec le numéro de la porte

function GameState.reportDoorOpened(number: number)
	if number > GameState.LatestDoor then
		GameState.LatestDoor = number
		doorOpened:Fire(number)
	end
end

return GameState
