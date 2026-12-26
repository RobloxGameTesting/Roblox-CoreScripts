local ExpChat = script:FindFirstAncestor("ExpChat")
local ExpChatShared = require(ExpChat.Parent.ExpChatShared)
local Analytics = ExpChatShared.Analytics

local function getCounterName(p): string?
	if p.Status == Enum.TextChatMessageStatus.Success then
		local textChannel = p.TextChannel
		if textChannel then
			local name = textChannel.Name
			if string.find(name, "^RBX") == nil then
				return "expChatMessageReceivedSuccessCustom"
			end

			if name == "RBXGeneral" then
				return "expChatMessageReceivedSuccessGeneral"
			elseif name == "RBXSystem" then
				return "expChatMessageReceivedSuccessSystem"
			elseif string.find(name, "^RBXWhisper") then
				return "expChatMessageReceivedSuccessWhisper"
			elseif string.find(name, "^RBXTeam") then
				return "expChatMessageReceivedSuccessTeam"
			end
			return "expChatMessageReceivedSuccessCustom"
		end
	end

	if p.Status == Enum.TextChatMessageStatus.Unknown then
		return "expChatMessageReceivedUnknown"
	elseif p.Status == Enum.TextChatMessageStatus.InvalidTextChannelPermissions then
		return "expChatMessageReceivedInvalidTextChannelPermissions"
	elseif p.Status == Enum.TextChatMessageStatus.InvalidPrivacySettings then
		return "expChatMessageReceivedInvalidPrivacySettings"
	elseif p.Status == Enum.TextChatMessageStatus.TextFilterFailed then
		return "expChatMessageReceivedTextFilterFailed"
	elseif p.Status == Enum.TextChatMessageStatus.Floodchecked then
		return "expChatMessageReceivedFloodchecked"
	elseif p.Status == Enum.TextChatMessageStatus.MessageTooLong then
		return "expChatMessageReceivedMessageTooLong"
	elseif p.Status == Enum.TextChatMessageStatus.ModerationTimeout then
		return "expChatMessageReceivedModerationTimeout"
	end
	return nil
end

return function(userId: number, p)
	local textSource = p.TextSource
	if textSource and userId == textSource.UserId then
		local counterName = getCounterName(p)

		if counterName then
			Analytics.reportCounter(counterName)
		end
	end
end