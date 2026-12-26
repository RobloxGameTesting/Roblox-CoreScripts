local getPlayersFromString = require(script.Parent.getPlayersFromString)
local ExpChatShared = script:FindFirstAncestor("ExpChatShared")

local parent = ExpChatShared.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatUseChatMuteStore = SharedFlags.FFlagExpChatUseChatMuteStore
local ChatMute = require(parent.ChatMute)

local metadatas = {
	["CoreScripts.TextChat.Mute.Error.TargetDoesNotExist"] = "Roblox.Mute.Error.PlayerNotFound",
	["CoreScripts.TextChat.Mute.Error.MultipleMatches"] = "Roblox.Mute.Error.MultipleMatches",
	["CoreScripts.TextChat.Mute.Error.CannotMuteSelf"] = "Roblox.Mute.Error.CannotMuteSelf",
	["CoreScripts.TextChat.Mute.Success"] = "Roblox.Mute.Info.Success",
}

local types = require(script.Parent.types)
return {
	name = script.Name,
	alias = { "/mute", "/m" },
	clientRun = function(object, p, text, p2)
		if FFlagExpChatUseChatMuteStore then
			local muteTarget = ChatMute.resolveMuteTarget(string.split(text, " ")[2], tostring(p))
			if muteTarget.playerInfo then
				ChatMute.mutePlayer(muteTarget.playerInfo)
			end
			return { key = muteTarget.key, args = muteTarget.args, metadata = metadatas[muteTarget.key] }
		end

		local parts = string.split(text, " ")
		local part = parts[2]
		if not part then
			return {
				key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
				args = { RBX_NAME = "" },
				metadata = "Roblox.Mute.Error.PlayerNotFound",
			}
		end

		local players = getPlayersFromString(object:getState().Players, part)
		if #players == 0 then
			return {
				key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
				args = { RBX_NAME = part },
				metadata = "Roblox.Mute.Error.PlayerNotFound",
			}
		end
		if #players > 1 then
			return {
				key = "CoreScripts.TextChat.Mute.Error.MultipleMatches",
				args = {},
				metadata = "Roblox.Mute.Error.MultipleMatches",
			}
		end
		local player = players[1]
		if player.userId == tostring(p) then
			return {
				key = "CoreScripts.TextChat.Mute.Error.CannotMuteSelf",
				args = {},
				metadata = "Roblox.Mute.Error.CannotMuteSelf",
			}
		end
		if p2 and p2.messagesStore then
			p2.messagesStore.muteUser(player.userId)
		else
			return {
				key = "CoreScripts.TextChat.MessageStatus.Warning.Unknown",
				args = {},
				metadata = "Roblox.Mute.Error.ContextNotAvailable",
			}
		end

		return {
			key = "CoreScripts.TextChat.Mute.Success",
			args = { RBX_NAME = player.nameToDisplay },
			metadata = "Roblox.Mute.Info.Success",
		}
	end,
}