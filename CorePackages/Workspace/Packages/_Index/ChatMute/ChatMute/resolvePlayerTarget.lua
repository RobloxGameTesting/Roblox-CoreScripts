local getPlayersFromService = require(script.Parent.getPlayersFromService)

local function resolvePlayerTarget(text: string?, userId: string, key: string)
	if not text or text == "" then
		return {
			key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
			args = { RBX_NAME = "" },
		}
	end

	local players = getPlayersFromService(text)

	if #players == 0 then
		return {
			key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
			args = { RBX_NAME = text },
		}
	end
	if #players > 1 then
		return {
			key = "CoreScripts.TextChat.Mute.Error.MultipleMatches",
			args = {},
		}
	end

	local playerInfo = players[1]

	if playerInfo.userId == userId then
		return {
			key = "CoreScripts.TextChat.Mute.Error.CannotMuteSelf",
			args = {},
		}
	end

	local v
	if string.sub(string.lower(text), 1, 1) == "@" then
		v = "@" .. playerInfo.username
	else
		v = playerInfo.displayName
	end

	return {
		key = key,
		args = { RBX_NAME = v },
		playerInfo = playerInfo,
	}
end

return resolvePlayerTarget