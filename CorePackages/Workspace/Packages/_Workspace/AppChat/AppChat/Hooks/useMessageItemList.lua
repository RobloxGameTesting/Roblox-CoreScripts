local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local DateTime = require(parent.Time).DateTime

local filterForLinksWithPolicy = require(AppChat.Components.ChatConversation.Utils.filterForLinksWithPolicy)
local populateMessageWithState = require(AppChat.Conversations.populateMessageWithState)
local GetConversationMessageViewModelStore = require(AppChat.Stores.GetConversationMessageViewModelStore)
local Types = require(AppChat.MessageData.Types)
local Enums = require(AppChat.MessageData.Enums)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatMessageTTIMilestones = require(AppChat.Flags.FFlagAppChatMessageTTIMilestones)
local FFlagAppChatIncrementalMessageItemList = require(AppChat.Flags.FFlagAppChatIncrementalMessageItemList)
local FFlagAppChatParseMessageTimestampsOnce = require(AppChat.Flags.FFlagAppChatParseMessageTimestampsOnce)
local FFlagAppChatFixMessageItemListStaleRefs = require(AppChat.Flags.FFlagAppChatFixMessageItemListStaleRefs)
local FFlagAppChatMessageItemListCurrentOnSwitch = require(AppChat.Flags.FFlagAppChatMessageItemListCurrentOnSwitch)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local MessageStatus = Enums.MessageStatus
local MessageType = Enums.MessageType

local function toLuaDateTime(created_at: string?) -- 4 equivalent calls inferred from this helper
	if created_at == nil or created_at == "" then
		return nil
	end
	local success, result = pcall(function()
		return DateTime.fromIsoDate(created_at)
	end)
	if success then
		return result
	end
	return nil
end

local function toLuaDateTimeFromMessage(p) -- 3 equivalent calls inferred from this helper
	local createdAtUnixMillis = p.createdAtUnixMillis
	if createdAtUnixMillis == nil then
		return toLuaDateTime(p.created_at) -- inferred equivalent call
	end
	return DateTime.fromUnixTimestampMillis(createdAtUnixMillis)
end

local function buildLegacyRepliesTo(data, byId)
	local replies_to = data.replies_to
	if replies_to == nil then
		return nil
	end

	local entry = byId[replies_to.id]
	if entry ~= nil then
		return Cryo.Dictionary.join(entry, {
			senderTargetId = tostring(entry.sender_user_id),
			sent = if FFlagAppChatParseMessageTimestampsOnce
				then toLuaDateTimeFromMessage(entry) -- inferred equivalent call
				else toLuaDateTime(entry.created_at), -- inferred equivalent call
			messageType = entry.type == MessageType.System and "System" or "PlainText",
		})
	end

	return {
		id = replies_to.id,
		content = replies_to.content,
		messageType = replies_to.type == MessageType.System and "System" or "PlainText",
		senderTargetId = tostring(replies_to.sender_user_id),
		sent = if FFlagAppChatParseMessageTimestampsOnce
			then toLuaDateTimeFromMessage(replies_to) -- inferred equivalent call
			else toLuaDateTime(replies_to.created_at), -- inferred equivalent call
	}
end

local function toLegacyMessage(data, p)
	local text = data.type == MessageType.System and "System" or "PlainText"
	return Cryo.Dictionary.join(data, {
		senderTargetId = tostring(data.sender_user_id),
		senderType = data.type,
		messageType = data.messageType or text,
		sent = if FFlagAppChatParseMessageTimestampsOnce
			then toLuaDateTimeFromMessage(data) -- inferred equivalent call
			else toLuaDateTime(data.created_at), -- inferred equivalent call
		moderationType = data.moderation_type,
		moderated = data.status == MessageStatus.Moderated,
		failed = data.status == MessageStatus.Failed,
		isSending = data.status == MessageStatus.Pending,
		filteredForReceivers = data.filtered_for_receivers,
		contentToDisplay = data.content_to_display,
		repliesTo = buildLegacyRepliesTo(data, p),
	})
end

local function applyGroupedVariant(populatedMessage, p: string?) -- 1 equivalent call inferred from this helper
	if p == nil then
		return populatedMessage
	end

	local groupedMessageVariant = Enums.GroupedMessageVariant
	if p == groupedMessageVariant.Single then
		populatedMessage.isNewSender = true
		populatedMessage.isLastMessageInMessageGroup = true
	elseif p == groupedMessageVariant.First then
		populatedMessage.isNewSender = true
		populatedMessage.isLastMessageInMessageGroup = false
	elseif p == groupedMessageVariant.Middle then
		populatedMessage.isNewSender = false
		populatedMessage.isLastMessageInMessageGroup = false
	elseif p == groupedMessageVariant.Last then
		populatedMessage.isNewSender = false
		populatedMessage.isLastMessageInMessageGroup = true
	end

	return populatedMessage
end

local function buildPopulatedMessage(p, p2: string?, p3, p4, p5, users, localUserId: string, p6: number)
	local v = {
		Users = users,
		LocalUserId = localUserId,
	}
	local populatedMessage = populateMessageWithState(
		v,
		p,
		p.id,
		p5,
		p3,
		p.isSending == true,
		p4
	)
	applyGroupedVariant(populatedMessage, p2) -- inferred equivalent call

	local stableKey = populatedMessage.stableKey or populatedMessage.messageId
	populatedMessage.stable_key = `{stableKey}_{p6}`
	return populatedMessage
end

local function buildMessageRows(p, p2, row, p3: string?, p4, users, localUserId: string)
	local result = filterForLinksWithPolicy(p)
	local populatedMessages = table.create(#result)
	for i, v in result do
		local v2 = result[i + 1] or p2
		local v3 = if #result == 1 then p3 else nil
		local populatedMessage = buildPopulatedMessage(
			v,
			v3,
			row,
			v2,
			p4,
			users,
			localUserId,
			i
		)
		table.insert(populatedMessages, populatedMessage)
		row = populatedMessage
	end
	return populatedMessages
end

local function buildMessageItemList(list, dict, callback, p, users, localUserId: string)
	if #list == 0 or p == nil then
		return {}
	end

	local filteredMap = Cryo.List.filterMap(list, function(item)
		local data = dict[item]
		if data == nil then
			return nil
		end
		return toLegacyMessage(data, dict)
	end)

	local messageRows = {}
	local messageRow

	for i = #filteredMap, 1, -1 do
		local filtered = filteredMap[i]
		local filtered2 = if i > 1 then filteredMap[i - 1] else nil
		local messageRows2 = buildMessageRows(
			filtered,
			filtered2,
			messageRow,
			callback(filtered.id),
			p,
			users,
			localUserId
		)
		for _, messageRow2 in messageRows2 do
			table.insert(messageRows, messageRow2)
		end
		messageRow = messageRows2[#messageRows2] or messageRow
	end

	return Cryo.List.reverse(messageRows)
end

local function createIncrementalMessageItemList()
	local byId = {}
	local v = {}
	local len = 0
	local id
	local conversationType
	local lastLocalUserId

	return function(list, messages, callback, data, users, localUserId: string)
		if #list == 0 or data == nil then
			byId = {}
			len = 0
			if #v > 0 then
				v = {}
			end
			return v
		end

		if data.id ~= id or data.conversationType ~= conversationType or localUserId ~= lastLocalUserId then
			byId = {}
			id = data.id
			conversationType = data.conversationType
			lastLocalUserId = localUserId
		end

		local messages2 = {}
		for _, item in list do
			local message = messages[item]
			if message ~= nil then
				table.insert(messages2, message)
			end
		end

		local function getReplyTarget(message) -- 2 equivalent calls inferred from this helper
			return if message.replies_to ~= nil then messages[message.replies_to.id] else nil
		end

		local legacyMessagesById = {}
		local function getLegacyMessage(message) -- 2 equivalent calls inferred from this helper
			local legacyMessage = legacyMessagesById[message.id]
			if legacyMessage ~= nil then
				return legacyMessage
			end
			local entry = byId[message.id]
			local legacyMessage2
			if entry ~= nil and entry.message == message and entry.replyTarget == getReplyTarget(message) then -- inferred equivalent call
				legacyMessage2 = entry.legacyMessage
			else
				legacyMessage2 = toLegacyMessage(message, messages)
			end

			legacyMessagesById[message.id] = legacyMessage2
			return legacyMessage2
		end

		local byId2 = {}
		local flag = false
		local row
		local count = 0

		for i = #messages2, 1, -1 do
			local message = messages2[i]
			local olderMessage = messages2[i + 1]
			local newerMessage = messages2[i - 1]
			local replyTarget = getReplyTarget(message) -- inferred equivalent call
			local groupedVariant = callback(message.id)
			local hasSender = users ~= nil and users[tostring(message.sender_user_id)] ~= nil
			local fetchedOldestMessage = olderMessage == nil and data.fetchedOldestMessage == true

			local v2 = byId[message.id]
			if
				v2 == nil
				or v2.message ~= message
				or v2.replyTarget ~= replyTarget
				or v2.olderMessage ~= olderMessage
				or v2.newerMessage ~= newerMessage
				or v2.groupedVariant ~= groupedVariant
				or v2.hasSender ~= hasSender
				or v2.showsOldestDateTime ~= fetchedOldestMessage
			then
				flag = true
				local legacyMessage = getLegacyMessage(message) -- inferred equivalent call
				local legacyMessage2 = if newerMessage ~= nil then getLegacyMessage(newerMessage) else nil -- inferred equivalent call
				v2 = {
					message = message,
					replyTarget = replyTarget,
					legacyMessage = legacyMessage,
					olderMessage = olderMessage,
					newerMessage = newerMessage,
					groupedVariant = groupedVariant,
					hasSender = hasSender,
					showsOldestDateTime = fetchedOldestMessage,
					rows = buildMessageRows(
						legacyMessage,
						legacyMessage2,
						row,
						groupedVariant,
						data,
						users,
						localUserId
					),
				}
			end

			byId2[message.id] = v2
			count += #v2.rows
			row = v2.rows[#v2.rows] or row
		end

		byId = byId2
		if not flag and #messages2 == len then
			return v
		end
		len = #messages2

		local rows = table.create(count)
		for _, message in messages2 do
			local rows2 = byId2[message.id].rows
			for i = #rows2, 1, -1 do
				table.insert(rows, rows2[i])
			end
		end
		v = rows
		return rows
	end
end

local function isSameItemListConversation(a, b): boolean
	if a == nil or b == nil then
		return a == b
	end
	return a.id == b.id
		and a.fetchedOldestMessage == b.fetchedOldestMessage
		and a.conversationType == b.conversationType
end

local function isSameUserIdSet(a, b): boolean
	for k in a do
		if not b[k] then
			return false
		end
	end
	for k in b do
		if not a[k] then
			return false
		end
	end
	return true
end

local function useItemListInputs(conversationId: string?, conversation, users, conversationMessageViewModelStore)
	local conversationMessageStore = conversationMessageViewModelStore.conversationMessageStore
	local conversationMessageListStore = conversationMessageViewModelStore.conversationMessageListStore

	local result = React.useMemo(function()
		local signal, setConversation = Signals.createSignal(conversation, isSameItemListConversation)
		local signal2, setUsers = Signals.createSignal(users)

		local computed = Signals.createComputed(function(p)
			local sender_user_idSet = {}
			local result = signal2(p)
			if conversationId == nil or result == nil then
				return sender_user_idSet
			end
			local messages = conversationMessageStore.messages(p)
			for _, orderedId in conversationMessageListStore.getOrderedIds(conversationId, p) do
				local message = messages[orderedId]
				if message ~= nil then
					local sender_user_id = tostring(message.sender_user_id)
					if result[sender_user_id] ~= nil then
						sender_user_idSet[sender_user_id] = true
					end
				end
			end
			return sender_user_idSet
		end, isSameUserIdSet)

		return {
			getConversation = signal,
			setConversation = setConversation,
			getUsers = signal2,
			setUsers = setUsers,
			getKnownSenderIds = computed,
		}
	end, { conversationId, conversationMessageStore, conversationMessageListStore })

	React.useLayoutEffect(function()
		SignalsExperimental.batch(function()
			result.setConversation(conversation)
			result.setUsers(users)
		end)
	end, { result, conversation, users })

	return result
end

local function useMessageItemList(conversationId: string?, current, value: string?, current2)
	local conversationMessageViewModelStore = React.useMemo(function()
		return GetConversationMessageViewModelStore(false)
	end, {})
	local conversationMessageStore = conversationMessageViewModelStore.conversationMessageStore
	local conversationMessageListStore = conversationMessageViewModelStore.conversationMessageListStore

	local ref = React.useRef(current2)
	ref.current = current2
	local ref2 = React.useRef(current)
	ref2.current = current

	local itemListInputs
	if FFlagAppChatFixMessageItemListStaleRefs then
		itemListInputs = useItemListInputs(conversationId, current2, current, conversationMessageViewModelStore)
	end

	local computed = React.useMemo(function()
		if conversationId == nil then
			return Signals.createComputed(function()
				return {}
			end)
		end

		local messageItemList =
			if FFlagAppChatIncrementalMessageItemList then createIncrementalMessageItemList() else buildMessageItemList

		return Signals.createComputed(function(p)
			local orderedIds = conversationMessageListStore.getOrderedIds(conversationId, p)
			local messages = conversationMessageStore.messages(p)
			local text = tostring(value or "")

			local current = ref.current
			local current3 = ref2.current
			if FFlagAppChatFixMessageItemListStaleRefs then
				local currentItemListInputs = itemListInputs
				current = currentItemListInputs.getConversation(p)
				currentItemListInputs.getKnownSenderIds(p)
				current3 = currentItemListInputs.getUsers(false)
			end

			if current == nil then
				return {}
			end

			local active = FFlagAppChatPerfTracking
				and FFlagAppChatMessageTTIMilestones
				and AppChatPerfTracker.isActive(AppChatPerfTracker.Events.ChatConversationTTI, {
					conversationId = conversationId,
				})
			if active then
				local v = { conversationId = conversationId }
				AppChatPerfTracker.trackMilestone(
					AppChatPerfTracker.Events.ChatConversationTTI,
					AppChatPerfTracker.Milestone.DataProcessingStarted.Name,
					v
				)
				AppChatPerfTracker.trackSubphase(
					AppChatPerfTracker.Events.ChatConversationTTI,
					AppChatPerfTracker.Milestone.DataProcessingStarted.Name,
					AppChatPerfTracker.Milestone.DataProcessingStarted.Subphase.DataUpdate,
					v
				)
			end

			local result = messageItemList(
				orderedIds,
				messages,
				function(p2)
					return conversationMessageViewModelStore.getGroupedVariant(p2, conversationId)(p)
				end,
				current,
				current3,
				text
			)

			if active then
				local v = { conversationId = conversationId }
				AppChatPerfTracker.trackMilestone(
					AppChatPerfTracker.Events.ChatConversationTTI,
					AppChatPerfTracker.Milestone.DataProcessingCompleted.Name,
					v
				)
				AppChatPerfTracker.trackSubphase(
					AppChatPerfTracker.Events.ChatConversationTTI,
					AppChatPerfTracker.Milestone.DataProcessingCompleted.Name,
					AppChatPerfTracker.Milestone.DataProcessingCompleted.Subphase.DataUpdate,
					v
				)
			end

			return result
		end)
	end, {
		conversationId,
		value,
		conversationMessageViewModelStore,
		conversationMessageStore,
		conversationMessageListStore,
		itemListInputs,
	})
	if FFlagAppChatMessageItemListCurrentOnSwitch then
		useSignalState(computed)
		return computed(false)
	end
	return useSignalState(computed)
end

return {
	useMessageItemList = useMessageItemList,
	buildMessageItemList = buildMessageItemList,
	createIncrementalMessageItemList = createIncrementalMessageItemList,
}