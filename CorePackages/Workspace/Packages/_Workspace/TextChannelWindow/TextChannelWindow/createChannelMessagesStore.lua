local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")
local parent = TextChannelWindow.Parent

local Signals = require(parent.Signals)
local Message = require(script.Parent.Message)

local function createChannelMessagesStore(p)
	local dict = {}

	local function getOrCreate(key)
		if not dict[key] then
			local signal, setByMessageId = Signals.createSignal({})
			local signal2, setOrderedIds = Signals.createSignal({})

			local computed = Signals.createComputed(function(p)
				local keys = signal2(p)
				local result = signal(p)
				local result2 = table.create(#keys)
				for _, key in keys do
					local entry = result[key]
					if entry then
						table.insert(result2, entry)
					end
				end
				return result2
			end)

			dict[key] = {
				getByMessageId = signal,
				setByMessageId = setByMessageId,
				getOrderedIds = signal2,
				setOrderedIds = setOrderedIds,
				getMessages = computed,
				messageGetters = {},
			}
		end
		return dict[key]
	end

	local function upsertMessage(p, p2)
		local result = getOrCreate(p)
		local messageId = p2.messageId

		result.setByMessageId(function(p)
			local clone = table.clone(p)
			clone[messageId] = p2
			return clone
		end)

		local list = {}
		result.setOrderedIds(function(items)
			for _, item in items do
				if item == messageId then
					return items
				end
			end
			local clone = table.clone(items)
			table.insert(clone, messageId)
			if #clone > 200 then
				local list2 = table.create(200)
				table.move(clone, #clone - 200 + 1, #clone, 1, list2)
				if list then
					for i = 1, #clone - 200 do
						table.insert(list, clone[i])
					end
				end
				return list2
			end
			return clone
		end)

		if list and #list > 0 then
			result.setByMessageId(function(p)
				local clone = table.clone(p)
				for _, item in list do
					clone[item] = nil
				end
				return clone
			end)
			for _, item in list do
				result.messageGetters[item] = nil
			end
		end
	end

	local function isHistorical(p): boolean -- 1 equivalent call inferred from this helper
		return p ~= nil and p.isHistorical == true
	end

	local function insertHistorical(p2, list)
		local historyArm = if p and p.getHistoryArm then p.getHistoryArm() else nil
		if not historyArm or #list == 0 then
			return
		end

		local result = getOrCreate(p2)
		local result2 = result.getByMessageId(false)
		local orderedIds = result.getOrderedIds(false)

		local count = 0
		for _, orderedId in orderedIds do
			if not isHistorical(result2[orderedId]) then -- inferred equivalent call
				break
			end
			count += 1
		end

		local elapsed
		if historyArm.maxAgeSeconds > 0 then
			elapsed = workspace:GetServerTimeNow() - historyArm.maxAgeSeconds
		end
		local list2 = {}
		local messageIdSet = {}
		for _, item in list do
			local messageId = item.messageId
			if result2[messageId] ~= nil or messageIdSet[messageId] then
				continue
			end
			messageIdSet[messageId] = true
			if item.content ~= "" and not (elapsed and elapsed > item.timestamp.UnixTimestamp) then
				table.insert(list2, item)
			end
		end
		if #list2 == 0 then
			return
		end

		local difference = #orderedIds - count
		local clamped = math.max(0, math.min(historyArm.maxCount, 200 - difference))
		local list3 = table.move(orderedIds, 1, count, 1, table.create(count + #list2))
		for _, item in list2 do
			table.insert(list3, item.messageId)
		end

		local count2 = math.max(0, #list3 - clamped)
		local keys = table.move(list3, 1, count2, 1, table.create(count2))
		local v = table.move(list3, count2 + 1, #list3, 1, table.create(clamped + difference))
		table.move(orderedIds, count + 1, #orderedIds, #v + 1, v)

		result.setByMessageId(function(p)
			local clone = table.clone(p)
			for _, item in list2 do
				clone[item.messageId] = item
			end
			for _, key in keys do
				clone[key] = nil
			end
			return clone
		end)
		result.setOrderedIds(function()
			return v
		end)
		for _, key in keys do
			result.messageGetters[key] = nil
		end

		if p and p.logHistoryExposure then
			p.logHistoryExposure()
		end
	end

	local function removeMessage(p, key: string)
		local result = getOrCreate(p)

		result.setByMessageId(function(dict)
			if dict[key] == nil then
				return dict
			end
			local clone = table.clone(dict)
			clone[key] = nil
			return clone
		end)

		result.setOrderedIds(function(list)
			local index = table.find(list, key)
			if not index then
				return list
			end
			local clone = table.clone(list)
			table.remove(clone, index)
			return clone
		end)
	end

	local function insertIfAbsent(p, value)
		local result = getOrCreate(p)
		if result.getByMessageId(false)[value.messageId] ~= nil then
			return
		end
		upsertMessage(p, value)
	end

	local function removeChannelEntry(key)
		dict[key] = nil
	end

	local function clearChannel(key)
		local entry = dict[key]
		if not entry then
			return
		end
		entry.setByMessageId(function()
			return {}
		end)
		entry.setOrderedIds(function()
			return {}
		end)
		table.clear(entry.messageGetters)
	end

	local function getMessagesForChannel(p)
		return getOrCreate(p).getMessages
	end

	local function getMessageById(p, key: string)
		local result = getOrCreate(p)
		if not result.messageGetters[key] then
			result.messageGetters[key] = Signals.createComputed(function(p)
				return result.getByMessageId(p)[key]
			end)
		end
		return result.messageGetters[key]
	end

	return {
		insertHistorical = insertHistorical,
		upsertMessage = upsertMessage,
		removeMessage = removeMessage,
		insertIfAbsent = insertIfAbsent,
		removeChannelEntry = removeChannelEntry,
		clearChannel = clearChannel,
		getMessagesForChannel = getMessagesForChannel,
		getMessageById = getMessageById,
	}
end

return createChannelMessagesStore