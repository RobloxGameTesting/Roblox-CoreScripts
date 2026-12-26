local function getReplyLabelDescriptor(data)
	local senderIsLocalUser = data.senderIsLocalUser
	local senderRepliedToSelf = data.senderRepliedToSelf
	local senderRepliedToLocalUser = data.senderRepliedToLocalUser

	if senderIsLocalUser and senderRepliedToSelf then
		return "Feature.Chat.Label.YouRepliedToYou"
	end

	if data.isGroup then
		if senderIsLocalUser and not senderRepliedToSelf then
			return { "Feature.Chat.Label.Group.YouRepliedToThem", DISPLAY_NAME = data.repliedToName }
		end
		if not senderIsLocalUser and senderRepliedToLocalUser then
			return { "Feature.Chat.Label.Group.ThemRepliedToYou", DISPLAY_NAME = data.senderName }
		end
		if not senderIsLocalUser and senderRepliedToSelf then
			return { "Feature.Chat.Label.Group.ThemRepliedToThem", DISPLAY_NAME = data.senderName }
		end
		if not senderIsLocalUser and not senderRepliedToLocalUser then
			return {
				"Feature.Chat.Label.Group.ThemRepliedToOther",
				DISPLAY_NAME_1 = data.senderName,
				DISPLAY_NAME_2 = data.repliedToName,
			}
		end
	elseif senderIsLocalUser and not senderRepliedToSelf then
		return "Feature.Chat.Label.OneToOne.YouRepliedToThem"
	elseif not senderIsLocalUser and senderRepliedToLocalUser then
		return "Feature.Chat.Label.OneToOne.ThemRepliedToYou"
	elseif not senderIsLocalUser and senderRepliedToSelf then
		return "Feature.Chat.Label.OneToOne.ThemRepliedToThem"
	end

	return "Feature.Chat.Label.UnknownUser"
end

return getReplyLabelDescriptor