local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local ChatMute = require(parent.ChatMute)

local ExpChatShared = require(parent.ExpChatShared)

local SharedFlags = require(parent.SharedFlags)
local FFlagExpChatUseChatMuteStore = SharedFlags.FFlagExpChatUseChatMuteStore
local FFlagAbuseReportVoiceMute = SharedFlags.FFlagAbuseReportVoiceMute

local function voiceMutePlayer(userId: number, object) -- 2 equivalent calls inferred from this helper
	if not FFlagAbuseReportVoiceMute or not object then
		return
	end
	local participants = object.participants
	if not participants then
		return
	end
	local participant = participants[tostring(userId)]
	if participant and not participant.isMutedLocally then
		object:ToggleMutePlayer(userId, "igm-report-v2")
	end
end

function muteUser(userId: number, player, object): boolean
	if not userId or not player then
		return false
	elseif userId == player.UserId then
		return false
	end

	if FFlagExpChatUseChatMuteStore then
		ChatMute.mutePlayer({ userId = tostring(userId) })
		if FFlagAbuseReportVoiceMute then
			voiceMutePlayer(userId, object) -- inferred equivalent call
		end
		return true
	end

	local context = ExpChatShared.context
	if context.store then
		if context.messagesStore then
			context.messagesStore.muteUser(userId)
			if FFlagAbuseReportVoiceMute then
				voiceMutePlayer(userId, object) -- inferred equivalent call
			end
			return true
		end
		return false
	end

	return false
end

function isUserMuted(p: number)
	if not p then
		return false
	end

	if FFlagExpChatUseChatMuteStore then
		return ChatMute.isUserIdMuted(tostring(p))
	end

	local context = ExpChatShared.context
	if context.store then
		if context.messagesStore then
			local mutedUserIds = context.messagesStore.getMutedUserIds(false)
			return mutedUserIds[tostring(p)] == true
		end
		return false
	end

	return false
end

return {
	isUserMuted = isUserMuted,
	muteUser = muteUser,
}