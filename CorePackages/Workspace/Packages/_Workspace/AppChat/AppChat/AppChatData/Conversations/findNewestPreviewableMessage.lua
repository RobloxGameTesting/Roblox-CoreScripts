local AppChat = script:FindFirstAncestor("AppChat")

local Types = require(AppChat.AppChatData.Types)
local getMessageSentDateTime = require(AppChat.Utils.getMessageSentDateTime)
local getUnixTimestampSeconds = require(AppChat.Utils.getUnixTimestampSeconds)
local isMessagePreviewable = require(AppChat.Utils.isMessagePreviewable)

local function findNewestPreviewableMessage(items, p: number)
	local newestPreviewableMessage
	local v = p
	for _, item in items do
		if item == nil or not isMessagePreviewable(item) then
			continue
		end

		local messageSentDateTime = getMessageSentDateTime(item)
		local unixTimestampSeconds = getUnixTimestampSeconds(messageSentDateTime)
		if unixTimestampSeconds ~= nil and unixTimestampSeconds > v then
			v = unixTimestampSeconds
			newestPreviewableMessage = {
				messageId = item.id,
				sentDateTime = messageSentDateTime,
				sentUnixSeconds = unixTimestampSeconds,
			}
		end
	end
	return newestPreviewableMessage
end

return findNewestPreviewableMessage