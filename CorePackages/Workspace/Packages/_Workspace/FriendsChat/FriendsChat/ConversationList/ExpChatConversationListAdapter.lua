local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local AppChat = require(parent.AppChat)
local AppChatNetworking = require(parent.AppChatNetworking)
local ConversationChannels = require(parent.AppChat.ConversationChannels)
local createConversationFromFriendPlaceholder = require(parent.AppChat.createConversationFromFriendPlaceholder)
local fetchConversationDetailsToSignals = require(parent.AppChat.fetchConversationDetailsToSignals)
local fetchConversationListPageToSignals = require(parent.AppChat.fetchConversationListPageToSignals)
local getConversationTitle = require(parent.AppChat.getConversationTitle)
local GetConversationStore = require(parent.AppChat.GetConversationStore)
local logger = AppChat.Components.ChatConversation.logger

local function getConversationStore() -- 4 equivalent calls inferred from this helper
	return GetConversationStore(false)
end

local function isFriendPlaceholder(text: string?, p): boolean
	if text == nil or text == "" then
		return false
	end
	local conversation = getConversationStore().getConversation(text, p or false) -- inferred equivalent call
	if conversation ~= nil then
		return conversation.source == ConversationChannels.Source.Friends
	end
	return string.sub(text, 1, 8) == "friends:"
end

local function markConversationRead(p: string, flag: boolean?)
	local conversationStore = getConversationStore() -- inferred equivalent call
	local conversation = conversationStore.getConversation(p, false)
	local flag2 = flag == true
	if conversation == nil then
		if not flag2 then
			return
		end
	elseif conversation.hasUnreadMessages == true then
		local clone = table.clone(conversation)
		clone.hasUnreadMessages = false
		conversationStore.upsertConversation(clone, false)
		flag2 = true
	end

	if not flag2 then
		return
	end

	return AppChatNetworking.http.MarkConversationRead(nil, p):catch(function(err)
		logger:warning(`Failed to mark conversation read for {p}: {tostring(err)}`)
	end)
end

local function removeConversation(p: string)
	getConversationStore().removeConversation(p) -- inferred equivalent call
end

local function getMessageTimestamp(p) -- 2 equivalent calls inferred from this helper
	if type(p.created_at) == "string" then
		local success, result = pcall(function()
			return DateTime.fromIsoDate(p.created_at)
		end)
		if success then
			return result
		end
	end

	return nil
end

local function getUnixTime(lastUpdated) -- 2 equivalent calls inferred from this helper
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

local function getPreviewContent(p) -- 2 equivalent calls inferred from this helper
	return p.preview_content or p.content
end

local function getMessageUnixTime(item) -- 2 equivalent calls inferred from this helper
	local messageTimestamp = getMessageTimestamp(item) -- inferred equivalent call
	return if messageTimestamp ~= nil then messageTimestamp.UnixTimestamp else nil
end

local function isPreviewableMessage(item): boolean -- 1 equivalent call inferred from this helper
	return item ~= nil and item.id ~= nil and item.is_previewable == true and getPreviewContent(item) ~= nil -- inferred equivalent call
end

local function getNewestPreviewableMessage(items)
	local newestPreviewableMessage
	local maxMessageUnixTime
	for _, item in items do
		if not isPreviewableMessage(item) then -- inferred equivalent call
			continue
		end
		local messageUnixTime = getMessageUnixTime(item) -- inferred equivalent call
		if newestPreviewableMessage == nil then
			newestPreviewableMessage = item
			maxMessageUnixTime = messageUnixTime
		elseif messageUnixTime ~= nil and (maxMessageUnixTime == nil or messageUnixTime > maxMessageUnixTime) then
			newestPreviewableMessage = item
			maxMessageUnixTime = messageUnixTime
		end
	end
	return newestPreviewableMessage
end

local function shouldUpdatePreview(conversation, messageTimestamp): boolean -- 1 equivalent call inferred from this helper
	if messageTimestamp == nil then
		return true
	end

	local unixTime = getUnixTime(conversation.lastUpdated) -- inferred equivalent call
	return unixTime == nil or unixTime <= messageTimestamp.UnixTimestamp
end

local function isUnreadCandidateMessage(item, p): boolean -- 1 equivalent call inferred from this helper
	if item == nil or item.is_badgeable ~= true then
		return false
	end
	local sender_user_id = item.sender_user_id
	if sender_user_id == nil then
		return false
	end
	if p ~= nil and p.localUserId ~= nil and tostring(sender_user_id) == tostring(p.localUserId) then
		return false
	end
	return true
end

local function hasNewerUnreadMessage(items, p): boolean
	if p == nil or p.hasUnreadMessages ~= true then
		return false
	end

	local unixTime = getUnixTime(p.unreadFreshnessLastUpdated) or 0 -- inferred equivalent call

	for _, item in items do
		if isUnreadCandidateMessage(item, p) then -- inferred equivalent call
			local messageUnixTime = getMessageUnixTime(item) -- inferred equivalent call
			if messageUnixTime ~= nil and messageUnixTime > unixTime then
				return true
			end
		end
	end
	return false
end

local function updateConversationPreviewFromMessages(p: string, items, p2)
	local conversationStore = getConversationStore() -- inferred equivalent call
	local conversation = conversationStore.getConversation(p, false)
	if conversation == nil then
		if p2 ~= nil and p2.refreshListOnMissingConversation == true then
			fetchConversationListPageToSignals():catch(function(err)
				logger:warning(`Failed to refresh conversation list after realtime update: {tostring(err)}`)
			end)
		end

		return false, hasNewerUnreadMessage(items, p2)
	end

	local v

	local newestPreviewableMessage = getNewestPreviewableMessage(items)
	if newestPreviewableMessage ~= nil then
		local messageTimestamp = getMessageTimestamp(newestPreviewableMessage) -- inferred equivalent call
		if shouldUpdatePreview(conversation, messageTimestamp) then -- inferred equivalent call
			v = table.clone(conversation)
			v.previewMessageId = tostring(newestPreviewableMessage.id)
			v.previewContent = getPreviewContent(newestPreviewableMessage) -- inferred equivalent call
			v.lastUpdated = messageTimestamp or DateTime.now()
		end
	end

	local newerUnreadMessage = hasNewerUnreadMessage(items, p2)
	if conversation.hasUnreadMessages ~= true and newerUnreadMessage then
		v = v or table.clone(conversation)
		v.hasUnreadMessages = true
	end

	if v == nil then
		return false, newerUnreadMessage
	end

	conversationStore.upsertConversation(v, false)
	return true, newerUnreadMessage
end

return {
	ConversationSource = ConversationChannels.Source,
	createConversationFromFriendPlaceholder = createConversationFromFriendPlaceholder,
	fetchConversationDetailsToSignals = fetchConversationDetailsToSignals,
	fetchConversationListPageToSignals = fetchConversationListPageToSignals,
	getConversationStore = getConversationStore,
	getConversationTitle = getConversationTitle,
	isFriendPlaceholder = isFriendPlaceholder,
	markConversationRead = markConversationRead,
	removeConversation = removeConversation,
	updateConversationPreviewFromMessages = updateConversationPreviewFromMessages,
}