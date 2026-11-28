--[[
	Textes du jeu en français et en anglais.
	La langue est choisie automatiquement selon la langue du joueur sur Roblox :
	français si sa langue commence par "fr", anglais sinon.
	%s est remplacé par une valeur (numéro de porte, de clé…).
]]

local Strings = {}

Strings.T = {
	-- Invites d'interaction
	prompt_open = { fr = "Ouvrir", en = "Open" },
	prompt_pickup = { fr = "Ramasser", en = "Pick up" },
	prompt_hide = { fr = "Se cacher", en = "Hide" },
	door_number = { fr = "Porte %s", en = "Door %s" },
	key_object = { fr = "Clé %s", en = "Key %s" },

	-- Messages
	door_locked = { fr = "Verrouillée. Il faut la clé %s.", en = "Locked. You need key %s." },
	key_found = { fr = "Clé %s récupérée", en = "Key %s picked up" },
	wardrobe_busy = { fr = "Quelqu'un est déjà caché ici.", en = "Someone is already hiding here." },
	wardrobe_creak = { fr = "L'armoire grince… attends un peu.", en = "The wardrobe creaks… wait a moment." },
	ejected = { fr = "Tu as respiré trop fort…", en = "You breathed too loudly…" },

	-- Cachette
	hide_exit = { fr = "Sortir", en = "Leave" },
	breath_hold = { fr = "Retiens ton souffle !", en = "Hold your breath!" },
	breath_button = { fr = "Souffle", en = "Breath" },

	-- Prologue
	floor_lobby = { fr = "RDC", en = "LOBBY" },
	floor_1 = { fr = "ÉTAGE 1", en = "FLOOR 1" },
	prologue_end = { fr = "FIN DU PROLOGUE", en = "END OF PROLOGUE" },
	chapter1_title = { fr = "CHAPITRE 1\nLes chambres", en = "CHAPTER 1\nThe Rooms" },
}

function Strings.lang(localeId: string?): string
	if localeId and string.lower(string.sub(localeId, 1, 2)) == "fr" then
		return "fr"
	end
	return "en"
end

function Strings.get(key: string, lang: string, ...: any): string
	local entry = Strings.T[key]
	if not entry then
		return key
	end

	local text = entry[lang] or entry.en
	local count = select("#", ...)
	if count == 0 then
		return text
	end

	local args = table.pack(...)
	for i = 1, args.n do
		args[i] = tostring(args[i])
	end
	return string.format(text, table.unpack(args, 1, args.n))
end

return Strings
