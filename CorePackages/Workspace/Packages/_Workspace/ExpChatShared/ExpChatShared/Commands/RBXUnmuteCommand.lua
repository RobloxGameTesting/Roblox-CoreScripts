local getPlayersFromString = require(script.Parent.getPlayersFromString)
local ExpChatShared = script:FindFirstAncestor("ExpChatShared")

local parent = ExpChatShared.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatUseChatMuteStore = SharedFlags.FFlagExpChatUseChatMuteStore
local ChatMute = require(parent.ChatMute)

local metadatas = {
	["CoreScripts.TextChat.Mute.Error.TargetDoesNotExist"] = "Roblox.Unmute.Error.PlayerNotFound",
	["CoreScripts.TextChat.Mute.Error.MultipleMatches"] = "Roblox.Unmute.Error.MultipleMatches",
	["CoreScripts.TextChat.Mute.Error.CannotMuteSelf"] = "Roblox.Unmute.Error.CannotMuteSelf",
	["CoreScripts.TextChat.Unmute.Success"] = "Roblox.Unmute.Info.Success",
}

local types = require(script.Parent.types)
return {
	name = script.Name,
	alias = { "/unmute", "/um" },
	clientRun = function(object, p, text, p2)
		if FFlagExpChatUseChatMuteStore then
			local unmuteTarget = ChatMute.resolveUnmuteTarget(string.split(text, " ")[2], tostring(p))
			if unmuteTarget.playerInfo then
				ChatMute.unmutePlayer(unmuteTarget.playerInfo)
			end
			return { key = unmuteTarget.key, args = unmuteTarget.args, metadata = metadatas[unmuteTarget.key] }
		end

		local parts = string.split(text, " ")
		local part = parts[2]
		if not part then
			return {
				key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
				args = { RBX_NAME = "" },
				metadata = "Roblox.Unmute.Error.PlayerNotFound",
			}
		end

		local players = getPlayersFromString(object:getState().Players, part)
		if #players == 0 then
			return {
				key = "CoreScripts.TextChat.Mute.Error.TargetDoesNotExist",
				args = { RBX_NAME = part },
				metadata = "Roblox.Unmute.Error.PlayerNotFound",
			}
		end
		if #players > 1 then
			return {
				key = "InGame.Chat.Response.DisplayNameMultipleMatches",
				args = {},
				metadata = "Roblox.Unmute.Error.MultipleMatches",
			}
		end
		local player = players[1]
		if player.userId == tostring(p) then
			return {
				key = "CoreScripts.TextChat.Mute.Error.CannotMuteSelf",
				args = {},
				metadata = "Roblox.Unmute.Error.CannotMuteSelf",
			}
		end

		if p2 and p2.messagesStore then
			p2.messagesStore.unmuteUser(player.userId)
		else
			return {
				key = "CoreScripts.TextChat.MessageStatus.Warning.Unknown",
				args = {},
				metadata = "Roblox.Unmute.Error.ContextNotAvailable",
			}
		end

		return {
			key = "CoreScripts.TextChat.Unmute.Success",
			args = { RBX_NAME = player.nameToDisplay },
			metadata = "Roblox.Unmute.Info.Success",
		}
	end,
}