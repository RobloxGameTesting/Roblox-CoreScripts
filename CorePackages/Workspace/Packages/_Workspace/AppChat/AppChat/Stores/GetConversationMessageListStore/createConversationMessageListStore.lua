local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local createProxy = SignalsExperimental.createProxy

local ArraySet = require(AppChat.DataStructures.ArraySet)
local FFlagAppChatBatchMessageListPagePublication = require(AppChat.Flags.FFlagAppChatBatchMessageListPagePublication)
local FFlagAppChatIncrementalPaginationProjection = require(AppChat.Flags.FFlagAppChatIncrementalPaginationProjection)
local FFlagAppChatGroupedVariantNeighbourIds = require(AppChat.Flags.FFlagAppChatGroupedVariantNeighbourIds)
local FFlagAppChatRefreshHistoryOnPush = require(parent.SharedFlags).FFlagAppChatRefreshHistoryOnPush

local function newConversationOrdering() -- 1 equivalent call inferred from this helper
	return { messageIds = ArraySet.new({}) }
end

local function newMessagePaginationMetadata() -- 1 equivalent call inferred from this helper
	return { nextPageCursor = nil, isLoading = false, fetchedOldest = false }
end

local function createConversationMessageListStore()
	local proxy = createProxy({})

	local proxy2 = createProxy({})

	local proxy3 = createProxy({})
	local proxy4 = createProxy({})

	local signals = {}
	local dict = {}
	local revision = 0
	local count = 0
	local keys = {}
	local dict2 = {}

	local v = if FFlagAppChatRefreshHistoryOnPush then {} else nil
	local function getPushHistory(key: string) -- 1 equivalent call inferred from this helper
		if not v then
			return nil
		end
		local v2 = v[key]
		if not v2 then
			v2 = {}
			v[key] = v2
		end
		return v2
	end

	local function confirmHistoryPage(p: string, kind: string?, list, p2)
		if kind and kind ~= "" or #list == 0 then
			return
		end
		local pushHistory = getPushHistory(p) -- inferred equivalent call
		if not pushHistory or pushHistory.anchorId and not table.find(list, pushHistory.anchorId) then
			return
		end
		if pushHistory.backfill then
			pushHistory.backfill.acceptHeadPage(p2, list)
		else
			pushHistory.anchorId = list[1]
		end
	end

	local function resumePushHistory(key: string)
		local v2 = if v then v[key] else nil
		return if v2 and v2.backfill then v2.backfill.resume() else nil
	end

	local function getMutation(key: string) -- 1 equivalent call inferred from this helper
		local signal = signals[key]
		if signal ~= nil then
			return signal
		end
		local signal2, v = Signals.createSignal(nil)
		signals[key] = signal2
		dict[key] = v
		return signal2
	end

	local function publishMutation(key: string, operation: string, messageIds, insertedIds, boundaryMessageId: string?)
		revision += 1
		getMutation(key) -- inferred equivalent call
		local v = {
			operation = operation,
			messageIds = table.clone(messageIds),
			insertedIds = table.clone(insertedIds),
			boundaryMessageId = boundaryMessageId,
			revision = revision,
		}
		if count > 0 then
			local list = dict2[key]
			if list == nil then
				list = {}
				dict2[key] = list
				table.insert(keys, key)
			end
			table.insert(list, v)
			return
		end
		dict[key](v)
	end

	local function publishQueuedMutations()
		local previousKeys = keys
		local mutations = dict2
		keys = {}
		dict2 = {}
		for _, previousKey in previousKeys do
			local mutations2 = mutations[previousKey]
			if #mutations2 == 1 then
				dict[previousKey](mutations2[1])
			else
				dict[previousKey]({
					operation = "Batch",
					messageIds = {},
					insertedIds = {},
					boundaryMessageId = nil,
					revision = mutations2[#mutations2].revision,
					mutations = mutations2,
				})
			end
		end
	end

	local function addTraceback(value)
		if type(value) == "string" then
			return debug.traceback(value, 2)
		end
		return value
	end

	local function batchMutations(callback) -- 3 equivalent calls inferred from this helper
		local success, result
		SignalsExperimental.batch(function()
			count += 1

			success, result = xpcall(callback, addTraceback)
			count -= 1
			if count == 0 then
				publishQueuedMutations()
			end
		end)
		if not success then
			error(result, 0)
		end
	end

	local function getOrDefaultOrdering(key: string) -- 3 equivalent calls inferred from this helper
		local entry = proxy[key]
		if entry ~= nil then
			return entry
		end
		return newConversationOrdering() -- inferred equivalent call
	end

	local function getOrDefaultMetadata(key: string) -- 2 equivalent calls inferred from this helper
		local entry = proxy2[key]
		if entry ~= nil then
			return entry
		end
		return newMessagePaginationMetadata() -- inferred equivalent call
	end

	local function getNeighbourKey(a: string, b: string): string -- 3 equivalent calls inferred from this helper
		return a .. "\0" .. b
	end

	local function writeNeighbourIds(key: string, p, value: number, p2: number)
		for i = math.max(value, 1), math.min(p2, p.messageIds:size()) do
			local neighbourKey = getNeighbourKey(key, p.messageIds:at(i)) -- inferred equivalent call
			proxy3[neighbourKey] = p.messageIds:at(i - 1)
			proxy4[neighbourKey] = p.messageIds:at(i + 1)
		end
	end

	local function clearNeighbourIds(key: string, items) -- 3 equivalent calls inferred from this helper
		for _, item in items do
			local neighbourKey = getNeighbourKey(key, item) -- inferred equivalent call
			proxy3[neighbourKey] = nil
			proxy4[neighbourKey] = nil
		end
	end

	local function runOrderingWrite(callback) -- 5 equivalent calls inferred from this helper
		if FFlagAppChatGroupedVariantNeighbourIds then
			batchMutations(callback) -- inferred equivalent call
		else
			callback()
		end
	end

	local function prependMessagesInternal(key: string, list)
		local defaultOrdering = getOrDefaultOrdering(key) -- inferred equivalent call
		local size = defaultOrdering.messageIds:size()
		local boundaryMessageId
		local list2 = {}
		if FFlagAppChatIncrementalPaginationProjection then
			boundaryMessageId = defaultOrdering.messageIds:at(1)
			local set = {}
			for _, item in list do
				if not defaultOrdering.messageIds:has(item) and not set[item] then
					set[item] = true
					table.insert(list2, item)
				end
			end
		end

		if not defaultOrdering.messageIds:prependAll(list) then
			if FFlagAppChatIncrementalPaginationProjection and #list > 0 then
				publishMutation(key, "Prepend", list, {}, nil)
			end
			return
		end

		proxy[key] = table.clone(defaultOrdering)
		if FFlagAppChatGroupedVariantNeighbourIds then
			writeNeighbourIds(key, defaultOrdering, 1, defaultOrdering.messageIds:size() - size + 1)
		end
		if FFlagAppChatIncrementalPaginationProjection then
			publishMutation(key, "Prepend", list, list2, boundaryMessageId)
		end
	end

	local function prependMessages(p: string, list)
		runOrderingWrite(function() -- inferred equivalent call
			prependMessagesInternal(p, list)
		end)
	end

	local function appendMessagesInternal(key: string, items)
		local defaultOrdering = getOrDefaultOrdering(key) -- inferred equivalent call
		local size = defaultOrdering.messageIds:size()
		local result = defaultOrdering.messageIds:at(size)

		local result2 = {}
		for _, item in items do
			if defaultOrdering.messageIds:add(item) then
				table.insert(result2, item)
			end
		end

		if #result2 > 0 then
			proxy[key] = table.clone(defaultOrdering)
		end
		if FFlagAppChatGroupedVariantNeighbourIds and #result2 > 0 then
			writeNeighbourIds(key, defaultOrdering, size, defaultOrdering.messageIds:size())
		end

		return result2, result
	end

	local function appendMessagesAndPublish(key: string, list) -- 1 equivalent call inferred from this helper
		local result, boundaryMessageId = appendMessagesInternal(key, list)
		if FFlagAppChatIncrementalPaginationProjection and #list > 0 then
			publishMutation(key, "Append", list, result, boundaryMessageId)
		end
	end

	local function appendMessages(p: string, list)
		runOrderingWrite(function() -- inferred equivalent call
			appendMessagesAndPublish(p, list) -- inferred equivalent call
		end)
	end

	local function removeMessageInternal(key: string, p: string)
		local entry = proxy[key]
		if entry == nil then
			return
		end
		local index = entry.messageIds:indexOf(p)
		if index == nil or not entry.messageIds:remove(p) then
			return
		end
		proxy[key] = table.clone(entry)
		if FFlagAppChatGroupedVariantNeighbourIds then
			clearNeighbourIds(key, { p }) -- inferred equivalent call

			writeNeighbourIds(key, entry, index - 1, index)
		end
		if FFlagAppChatIncrementalPaginationProjection then
			publishMutation(key, "Remove", { p }, {}, nil)
		end
	end

	local function removeMessage(a: string, b: string)
		runOrderingWrite(function() -- inferred equivalent call
			removeMessageInternal(a, b)
		end)
	end

	local function publishMessageUpdates(key: string, list) -- 1 equivalent call inferred from this helper
		if #list > 0 then
			publishMutation(key, "Update", list, {}, nil)
		end
	end

	local function reconcileHistory(key: string, p, callback)
		local messageIds = getOrDefaultOrdering(key).messageIds -- inferred equivalent call
		local arraySet = ArraySet.new(p)
		local maxIndex = 0
		for _, v in arraySet:values() do
			maxIndex = math.max(maxIndex, messageIds:indexOf(v) or 0)
		end

		local arraySet2 = ArraySet.new({})
		local count = 1
		for i, v in messageIds:values() do
			local index = arraySet:indexOf(v)
			if index then
				while index >= count do
					arraySet2:add((arraySet:at(count)))
					count += 1
				end
			else
				local result = arraySet:at(count)
				while result and not messageIds:has(result) do
					local result2 = callback(v, result)

					if result2 or result2 == nil and i < maxIndex then
						break
					end
					arraySet2:add(result)
					count += 1
					result = arraySet:at(count)
				end
				arraySet2:add(v)
			end
		end
		for i = count, arraySet:size() do
			arraySet2:add((arraySet:at(i)))
		end

		if Cryo.List.equals(arraySet2:values(), messageIds:values()) then
			if FFlagAppChatIncrementalPaginationProjection then
				publishMessageUpdates(key, arraySet:values()) -- inferred equivalent call
			end
			return
		end

		batchMutations(function() -- inferred equivalent call
			local v = { messageIds = arraySet2 }
			proxy[key] = v
			if FFlagAppChatGroupedVariantNeighbourIds then
				writeNeighbourIds(key, v, 1, arraySet2:size())
			end
			if FFlagAppChatIncrementalPaginationProjection then
				publishMutation(key, "Reset", {}, {}, nil)
				publishMutation(key, "Append", arraySet2:values(), arraySet2:values(), nil)
			end
		end)
	end

	local function setLoading(key: string, isLoading: boolean)
		local defaultMetadata = getOrDefaultMetadata(key) -- inferred equivalent call
		proxy2[key] = Cryo.Dictionary.union(defaultMetadata, { isLoading = isLoading })
	end

	local function updatePagination(key: string, kind: string?, fetchedOldest: boolean)
		local defaultMetadata = getOrDefaultMetadata(key) -- inferred equivalent call
		proxy2[key] = Cryo.Dictionary.union(defaultMetadata, {
			nextPageCursor = if kind and kind ~= "" then kind else defaultMetadata.nextPageCursor,
			isLoading = false,
			fetchedOldest = fetchedOldest,
		})
	end

	local function receivePageInternal(key: string, p, kind: string?) -- 3 equivalent calls inferred from this helper
		local result, boundaryMessageId = appendMessagesInternal(key, p)
		updatePagination(key, kind, kind == nil or kind == "")
		if FFlagAppChatIncrementalPaginationProjection then
			publishMutation(key, "AppendAndAdvanceCursor", p, result, boundaryMessageId)
		end
	end

	local function receivePage(p: string, p2, p3: string?)
		if FFlagAppChatGroupedVariantNeighbourIds then
			batchMutations(function() -- inferred equivalent call
				receivePageInternal(p, p2, p3) -- inferred equivalent call
			end)
		elseif FFlagAppChatBatchMessageListPagePublication then
			SignalsExperimental.batch(function()
				receivePageInternal(p, p2, p3) -- inferred equivalent call
			end)
		else
			receivePageInternal(p, p2, p3) -- inferred equivalent call
		end
	end

	local function clearConversationInternal(key: string)
		if v then
			v[key] = nil
		end
		if FFlagAppChatGroupedVariantNeighbourIds then
			local entry = proxy[key]
			if entry ~= nil then
				clearNeighbourIds(key, entry.messageIds:values()) -- inferred equivalent call
			end
		end
		proxy[key] = nil
		proxy2[key] = nil
		if FFlagAppChatIncrementalPaginationProjection then
			publishMutation(key, "Reset", {}, {}, nil)
		end
	end

	local function clearConversation(p: string)
		runOrderingWrite(function() -- inferred equivalent call
			clearConversationInternal(p)
		end)
	end

	local function clearInternal()
		if v then
			table.clear(v)
		end
		local keys = {}
		local set = {}
		for key, v2 in proxy do
			table.insert(keys, key)
			set[key] = true
			if FFlagAppChatGroupedVariantNeighbourIds and v2 ~= nil then
				clearNeighbourIds(key, v2.messageIds:values()) -- inferred equivalent call
			end
			proxy[key] = nil
		end
		for k in proxy2 do
			proxy2[k] = nil
		end
		if FFlagAppChatIncrementalPaginationProjection then
			for key in signals do
				if not set[key] then
					table.insert(keys, key)
				end
			end
			for _, key in keys do
				publishMutation(key, "Reset", {}, {}, nil)
			end
		end
	end

	local function clear()
		runOrderingWrite(clearInternal) -- inferred equivalent call
	end

	local function getIndex(key: string, p: string, p2)
		local entry = proxy(p2)[key]
		if entry == nil then
			return nil
		end
		return entry.messageIds:indexOf(p)
	end

	local function getOrderedIds(key: string, p)
		local entry = proxy(p)[key]
		if entry == nil then
			return {}
		end
		return entry.messageIds:values()
	end

	local function getPrevId(key: string, p: string, p2)
		local entry = proxy(p2)[key]
		if entry == nil then
			return nil
		end
		local index = entry.messageIds:indexOf(p)
		if index == nil or index <= 1 then
			return nil
		end
		return entry.messageIds:at(index - 1)
	end

	local function getNextId(key: string, p: string, p2)
		local entry = proxy(p2)[key]
		if entry == nil then
			return nil
		end
		local index = entry.messageIds:indexOf(p)
		if index == nil or entry.messageIds:size() <= index then
			return nil
		end
		return entry.messageIds:at(index + 1)
	end

	local function getNeighbourIds(p: string, p2: string, p3)
		local neighbourKey = getNeighbourKey(p, p2) -- inferred equivalent call
		return {
			prevId = proxy3(p3)[neighbourKey],
			nextId = proxy4(p3)[neighbourKey],
		}
	end

	local function getMetadata(key: string, p)
		return proxy2(p)[key]
	end

	return {
		conversations = proxy,
		metadata = proxy2,
		getMutation = getMutation,
		batchMutations = batchMutations,
		prependMessages = prependMessages,
		appendMessages = appendMessages,
		reconcileHistory = reconcileHistory,
		removeMessage = removeMessage,
		publishMessageUpdates = publishMessageUpdates,
		setLoading = setLoading,
		updatePagination = updatePagination,
		receivePage = receivePage,
		getPushHistory = getPushHistory,
		isCurrentPushHistory = function(key, p): boolean
			return v ~= nil and v[key] == p
		end,
		confirmHistoryPage = confirmHistoryPage,
		resumePushHistory = resumePushHistory,
		clearConversation = clearConversation,
		clear = clear,
		getIndex = getIndex,
		getOrderedIds = getOrderedIds,
		getPrevId = getPrevId,
		getNextId = getNextId,
		getNeighbourIds = getNeighbourIds,
		getMetadata = getMetadata,
	}
end

return createConversationMessageListStore