local LocalizationService = game:GetService("LocalizationService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local DomLocators = require(AppChat.Utils.DomLocators)
local getConversationTitle = require(AppChat.Conversations.getConversationTitle)
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local shouldShowOSAForConversation = require(AppChat.Utils.shouldShowOSAForConversation)
local shouldShowU13ChatOptInForConversation = require(AppChat.Utils.shouldShowU13ChatOptInForConversation)
local createConversationStore = require(AppChat.Stores.GetConversationStore.createConversationStore)

local createConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore.createConversationMessageStore)

local createConversationMessageListStore = require(AppChat.Stores.GetConversationMessageListStore.createConversationMessageListStore)
local getUnixTimestampMillis = require(AppChat.Utils.getUnixTimestampMillis)
local Enums = require(AppChat.MessageData.Enums)
local Types = require(AppChat.MessageData.Types)
local Localization = require(parent.RobloxAppLocales).Localization
local FFlagEnableExperienceInviteCard = require(parent.SharedFlags).FFlagEnableExperienceInviteCard

local FFlagAppChatDerivedConversationLatestActivity = require(AppChat.Flags.FFlagAppChatDerivedConversationLatestActivity)
local FFlagAppChatStartChattingSubtitle = require(AppChat.Flags.FFlagAppChatStartChattingSubtitle)

local MessageType = Enums.MessageType
local MessageVisibility = Enums.MessageVisibility

local function getFirstCardAltText(cards) -- 1 equivalent call inferred from this helper
	if type(cards) ~= "table" or type(cards[1]) ~= "table" then
		return nil
	end
	return if type(cards[1].alt_text) == "string" then cards[1].alt_text else nil
end

local function getContentFirstLine(text: string?) -- 2 equivalent calls inferred from this helper
	if type(text) ~= "string" then
		return ""
	end
	local parts = text:split("\n")
	return parts and parts[1] or ""
end

local function getHiddenMessageText() -- 1 equivalent call inferred from this helper
	return Localization.new(LocalizationService.RobloxLocaleId):Format("Feature.Chat.Label.MessageNotAvailable")
end

local function getStartChattingText()
	return Localization.new(LocalizationService.RobloxLocaleId):Format("Feature.Chat.Label.StartChatting")
end

local function hasNoMessages(conversation): boolean -- 1 equivalent call inferred from this helper
	return conversation.previewMessageId == nil
		and (conversation.previewContent == nil or conversation.previewContent == "")
end

local function getUnixTime(lastUpdated) -- 1 equivalent call inferred from this helper
	if lastUpdated == nil then
		return nil
	end
	if typeof(lastUpdated) == "DateTime" then
		return lastUpdated.UnixTimestamp
	end
	if type(lastUpdated) == "table" and lastUpdated.GetUnixTimestamp ~= nil then
		return lastUpdated:GetUnixTimestamp()
	end
	return nil
end

local function getLatestUnixSeconds(conversation, p) -- 1 equivalent call inferred from this helper
	local unixTimestampMillis = getUnixTimestampMillis(conversation.lastUpdated)
	local unixTimestampMillis2 = if p ~= nil then getUnixTimestampMillis(p.created_at) else nil

	local currentUnixTimestampMillis = unixTimestampMillis
	if unixTimestampMillis2 ~= nil and (unixTimestampMillis == nil or unixTimestampMillis < unixTimestampMillis2) then
		currentUnixTimestampMillis = unixTimestampMillis2
	end
	return if currentUnixTimestampMillis ~= nil then currentUnixTimestampMillis / 1000 else nil
end

local function isNewerPreviewThanServer(conversation, data): boolean -- 1 equivalent call inferred from this helper
	local unixTimestampMillis = getUnixTimestampMillis(conversation.lastUpdated)
	local unixTimestampMillis2 = getUnixTimestampMillis(data.created_at)
	return unixTimestampMillis2 ~= nil and (unixTimestampMillis == nil or unixTimestampMillis <= unixTimestampMillis2)
end

local function getSubtitle(conversation, data)
	if data ~= nil then
		local v
		if data.visibility == MessageVisibility.Hidden then
			v = getHiddenMessageText() -- inferred equivalent call
		else
			v = data.preview_content or data.content_to_display or data.content
		end

		if (v == nil or FFlagEnableExperienceInviteCard and v == "") and data.type == MessageType.System then
			v = getFirstCardAltText(data.cards) or v -- inferred equivalent call
		end
		return getContentFirstLine(v) -- inferred equivalent call
	elseif FFlagAppChatStartChattingSubtitle and hasNoMessages(conversation) then -- inferred equivalent call
		return getStartChattingText()
	end

	return getContentFirstLine(conversation.previewContent) -- inferred equivalent call
end

local function getTitle(conversation) -- 2 equivalent calls inferred from this helper
	return getConversationTitle(conversation) or ""
end

local function getLocatorTitle(conversation) -- 2 equivalent calls inferred from this helper
	return conversation.title or getTitle(conversation) -- inferred equivalent call
end

local function getCachedGetter(dict, key: string, key2: string, fn) -- 12 equivalent calls inferred from this helper
	local v = dict[key]
	if v then
		local entry = v[key2]
		if entry ~= nil then
			return entry
		end
	else
		v = {}
		dict[key] = v
	end

	local computed = Signals.createComputed(fn)
	v[key2] = computed
	return computed
end

local function createConversationViewModelStore(p, p2, p3)
	local v = {}

	local function getTitleGetter(p4: string)
		return getCachedGetter(v, p4, "title", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			if conversation ~= nil then
				return getTitle(conversation) -- inferred equivalent call
			end
			return nil
		end)
	end

	local function getNewestPreviewableMessageGetter(p: string) -- 2 equivalent calls inferred from this helper
		return getCachedGetter(v, p, "newestPreviewableMessage", function(p4) -- inferred equivalent call
			for _, orderedId in p3.getOrderedIds(p, p4) do
				local message = p2.getMessage(orderedId, p4)
				if message ~= nil and message.is_previewable == true then
					return message
				end
			end
			return nil
		end)
	end

	local function getSubtitleGetter(p4: string)
		return getCachedGetter(v, p4, "subtitle", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			if conversation == nil then
				return ""
			end

			if FFlagAppChatDerivedConversationLatestActivity then
				local data = getNewestPreviewableMessageGetter(p4)(p5) -- inferred equivalent call
				if data ~= nil and isNewerPreviewThanServer(conversation, data) then -- inferred equivalent call
					return getSubtitle(conversation, data)
				end
			end

			local message
			if conversation.previewMessageId ~= nil then
				message = p2.getMessage(conversation.previewMessageId, p5)
			end

			return getSubtitle(conversation, message)
		end)
	end

	local function getIsSubtitlePending(p4: string)
		return getCachedGetter(v, p4, "isSubtitlePending", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			return conversation ~= nil and useIsUserPending(conversation)
		end)
	end

	local function getHasUnreadMessages(p4: string)
		return getCachedGetter(v, p4, "hasUnreadMessages", function(p5): boolean -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			return conversation ~= nil and conversation.hasUnreadMessages == true
		end)
	end

	local function getHasGroupUp(p4: string)
		return getCachedGetter(v, p4, "hasGroupUp", function(p5): boolean -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			return conversation ~= nil and conversation.hasGroupUp == true
		end)
	end

	local function getShouldShowOSA(p4: string)
		return getCachedGetter(v, p4, "shouldShowOSA", function(p5): boolean -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			return conversation ~= nil and shouldShowOSAForConversation(conversation) == true
		end)
	end

	local function getShouldShowU13ChatOptIn(p4: string)
		return getCachedGetter(v, p4, "shouldShowU13ChatOptIn", function(p5): boolean -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			return conversation ~= nil and shouldShowU13ChatOptInForConversation(conversation) == true
		end)
	end

	local function getConversationType(p4: string)
		return getCachedGetter(v, p4, "conversationType", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			return if conversation ~= nil then conversation.conversationType else nil
		end)
	end

	local function getUnixTimeGetter(p4: string)
		return getCachedGetter(v, p4, "unixTime", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			if FFlagAppChatDerivedConversationLatestActivity then
				if conversation ~= nil then
					return getLatestUnixSeconds(conversation, getNewestPreviewableMessageGetter(p4)(p5)) -- inferred equivalent call
				end
				return nil
			end
			if conversation ~= nil then
				return (getUnixTime(conversation.lastUpdated)) -- inferred equivalent call
			end
			return nil
		end)
	end

	local function getTestId(p4: string)
		return getCachedGetter(v, p4, "testId", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			if conversation == nil then
				return nil
			end
			return DomLocators.chatLandingConversationEntry(getLocatorTitle(conversation)) -- inferred equivalent call
		end)
	end

	local function getLocatorTitleGetter(p4: string)
		return getCachedGetter(v, p4, "locatorTitle", function(p5) -- inferred equivalent call
			local conversation = p.getConversation(p4, p5)
			if conversation ~= nil then
				return getLocatorTitle(conversation) -- inferred equivalent call
			end
			return nil
		end)
	end

	return {
		getTitle = getTitleGetter,
		getSubtitle = getSubtitleGetter,
		getIsSubtitlePending = getIsSubtitlePending,
		getHasUnreadMessages = getHasUnreadMessages,
		getHasGroupUp = getHasGroupUp,
		getShouldShowOSA = getShouldShowOSA,
		getShouldShowU13ChatOptIn = getShouldShowU13ChatOptIn,
		getConversationType = getConversationType,
		getUnixTime = getUnixTimeGetter,
		getTestId = getTestId,
		getLocatorTitle = getLocatorTitleGetter,
	}
end

return createConversationViewModelStore