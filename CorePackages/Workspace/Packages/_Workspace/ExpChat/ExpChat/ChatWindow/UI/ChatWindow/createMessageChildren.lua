local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Dictionary = require(parent.llama).Dictionary

local ui = script:FindFirstAncestor("UI")
local TranslatedTextMessage = require(ui.TranslatedTextMessage)

local verifiedBadgeDisplayStore = require(parent.UserProfiles).Stores.VerifiedBadgeDisplayStore
local verifiedBadgeDisplayStoreValue = verifiedBadgeDisplayStore.get()

local FFlagEnableVerifiedBadgeStore = require(parent.SharedFlags).FFlagEnableVerifiedBadgeStore
local enableInExpChatRewrite = game:GetEngineFeature("EnableInExpChatRewrite")
local FFlagExpChatRewriteInline = require(ExpChat.Flags.FFlagExpChatRewriteInline)
local FFlagExpChatRenderHistoricalMessages = require(ExpChat.Flags.FFlagExpChatRenderHistoricalMessages)

local function getHistoricalCount(messages) -- 1 equivalent call inferred from this helper
	local count = 0
	for _, message in ipairs(messages) do
		if not message.isHistorical then
			break
		end
		count += 1
	end
	return count
end

local function createMessageChildren(props)
	local messages = props.messages
	local verifiedUserIds = props.verifiedUserIds
	local textTransparency = props.textTransparency
	local transparencyValue = props.transparencyValue
	local chatWindowSettings = props.chatWindowSettings
	local showTranslationButton = props.showTranslationButton
	local isSpatialUIEnabled = props.isSpatialUIEnabled
	local onTextMessageLabelButtonActivated = props.onTextMessageLabelButtonActivated
	local historicalCount = if FFlagExpChatRenderHistoricalMessages then getHistoricalCount(messages) else 0 -- inferred equivalent call
	local mapped = Dictionary.map(messages, function(props, index)
		if props.isVisibleInChatWindow then
			local isUserVerified
			if FFlagEnableVerifiedBadgeStore then
				isUserVerified = if props.userId
					then verifiedBadgeDisplayStoreValue.isBadgeVisible(tonumber(props.userId))
					else false
			elseif props.userId then
				isUserVerified = Dictionary.has(verifiedUserIds, props.userId)
			else
				isUserVerified = false
			end

			return React.createElement(TranslatedTextMessage, {
				message = props,
				LayoutOrder = index - historicalCount,
				isUserVerified = isUserVerified,
				textTransparency = textTransparency,
				transparencyValue = if enableInExpChatRewrite then transparencyValue else nil,
				onTextMessageLabelButtonActivated = onTextMessageLabelButtonActivated,
				chatWindowSettings = chatWindowSettings,
				showTranslationButton = showTranslationButton,
				isSpatialUIEnabled = isSpatialUIEnabled,
				onToggle = function() end,
				chatWindowTransparencyBindable = if FFlagExpChatRewriteInline then transparencyValue else nil,
			}), props.messageId
		end
		return nil, nil
	end)

	mapped["$layout"] = React.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return mapped
end

return createMessageChildren