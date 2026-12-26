local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local AppChatNetworking = require(parent.AppChatNetworking)
local DateTime = require(parent.Time).DateTime
local MessageModel = require(AppChat.Models.MessageModel)
local getUnixTimestampMillis = require(script.Parent.getUnixTimestampMillis)

local function getPushHistoryPreviewUpdate(items, p, p2)
	local unixTimestampMillis = getUnixTimestampMillis(p2)

	local unixTimestampMillis2 = getUnixTimestampMillis(p) or unixTimestampMillis
	local id
	for _, item in items do
		if item.is_previewable and MessageModel.DoRequiredFieldsPresentFromChannelsApi(item) then
			local unixTimestampMillis3 = getUnixTimestampMillis(item.created_at)
			if unixTimestampMillis3 and (not unixTimestampMillis2 or unixTimestampMillis3 > unixTimestampMillis2) then
				id = item.id
				unixTimestampMillis2 = unixTimestampMillis3
			end
		end
	end
	if id and unixTimestampMillis2 then
		return {
			previewMessageId = id,
			lastUpdated = if not unixTimestampMillis or unixTimestampMillis2 > unixTimestampMillis
				then DateTime.fromUnixTimestampMillis(unixTimestampMillis2)
				else nil,
		}
	end

	return nil
end

return getPushHistoryPreviewUpdate