local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent

local ChatMute = require(parent.ChatMute)

local ExpChatShared = require(parent.ExpChatShared)
local rbxMuteCommand = require(parent.ExpChatShared).Commands.RBXMuteCommand

local Constants = require(ChatLineReporting.Common.Constants)

local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatUseChatMuteStore = SharedFlags.FFlagExpChatUseChatMuteStore

local defineFastFlag = game:DefineFastFlag("ExpChatMuteByUserIdBeforeUsernameCheck", false)

function mutePlayer(data, player, flag)
	if FFlagExpChatUseChatMuteStore then
		if data.username == "" and (not defineFastFlag or not tonumber(data.userId)) then
			return {
				key = Constants.ErrorDoesNotExistKey,
				args = { RBX_NAME = data.displayName },
				metadata = "Roblox.Mute.Error.PlayerNotFound",
			}
		end
		if tonumber(data.userId) == player.UserId then
			return {
				key = Constants.ErrorSelfMuteKey,
				args = { RBX_NAME = data.displayName },
				metadata = "Roblox.Mute.Error.CannotMuteSelf",
			}
		end
		if tonumber(data.userId) then
			ChatMute.mutePlayer({ userId = data.userId })
			local metadata = flag and "Roblox.GlobalMute.Info.Success" or "Roblox.Mute.Info.Success"
			return {
				key = Constants.SuccessfulMuteKey,
				args = { RBX_NAME = data.displayName },
				metadata = metadata,
			}
		end
		local muteTarget = ChatMute.resolveMuteTarget(data.displayName, tostring(player.UserId))
		if muteTarget.playerInfo then
			ChatMute.mutePlayer(muteTarget.playerInfo)
		end
		return {
			key = muteTarget.key,
			args = muteTarget.args,
			metadata = muteTarget.playerInfo and "Roblox.Mute.Info.Success" or "Roblox.Mute.Error.Unknown",
		}
	end

	local context = ExpChatShared.context
	local v
	if flag then
		if tonumber(data.userId) then
			if context.globalMutedUsersStore then
				context.globalMutedUsersStore.muteGlobalUserId(data.userId)
				v = {
					key = Constants.SuccessfulMuteKey,
					args = { RBX_NAME = data.displayName },
					metadata = "Roblox.GlobalMute.Info.Success",
				}
			else
				v = {
					key = "CoreScripts.TextChat.MessageStatus.Warning.Unknown",
					args = { RBX_NAME = data.displayName },
					metadata = "Roblox.GlobalMute.Error.ContextNotAvailable",
				}
			end
		end
	elseif data.username == "" then
		v = {
			key = Constants.ErrorDoesNotExistKey,
			args = { RBX_NAME = data.displayName },
			metadata = "Roblox.Mute.Error.PlayerNotFound",
		}
	elseif tonumber(data.userId) == player.UserId then
		v = {
			key = Constants.ErrorSelfMuteKey,
			args = { RBX_NAME = data.displayName },
			metadata = "Roblox.Mute.Error.CannotMuteSelf",
		}
	elseif tonumber(data.userId) then
		if context.store then
			if context and context.messagesStore then
				context.messagesStore.muteUser(data.userId)
			else
				v = {
					key = "CoreScripts.TextChat.MessageStatus.Warning.Unknown",
					args = { RBX_NAME = data.displayName },
					metadata = "Roblox.Mute.Error.ContextNotAvailable",
				}
			end
		end
	else
		return rbxMuteCommand.clientRun(
			context.store,
			player.UserId,
			"/mute " .. data.displayName,
			context
		)
	end
	return v
end

return mutePlayer