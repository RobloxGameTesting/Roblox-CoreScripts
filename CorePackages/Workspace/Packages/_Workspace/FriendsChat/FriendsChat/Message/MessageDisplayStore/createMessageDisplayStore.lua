local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local GetConversationMessageStore = require(parent.AppChat.GetConversationMessageStore)

local classifyMessage = require(script.Parent.classifyMessage)
local buildRowDisplay = require(script.Parent.buildRowDisplay)
local createFrozenSortTimes = require(script.Parent.createFrozenSortTimes)
local createGetIsGroup = require(script.Parent.createGetIsGroup)
local resolveNameInfos = require(script.Parent.resolveNameInfos)
local getLocalUserId = require(script.Parent.Parent.Parent.Utils.getLocalUserId)

local v = {}

local function createMessageDisplayStore(callback, p: string?)
	local messageRowSpecsById = {}
	local frozenSortTimes = createFrozenSortTimes()

	local getIsGroup = createGetIsGroup(p)

	local function resolveForRowSpec(data, p)
		if data.kind == "userText" or data.kind == "hiddenUser" then
			return { namesByUserId = resolveNameInfos({ data.senderUserId }, p) }
		elseif data.kind == "replyHeader" then
			return {
				namesByUserId = resolveNameInfos({ data.senderUserId, data.repliedToUserId }, p),
				localUserId = getLocalUserId(),
				isGroup = getIsGroup(p),
			}
		end
		return {}
	end

	local function getMessageRowSpecs(id: string) -- 2 equivalent calls inferred from this helper
		local messageRowSpecs = messageRowSpecsById[id]
		if messageRowSpecs == nil then
			messageRowSpecs = Signals.createComputed(function(p)
				local message = GetConversationMessageStore(p).getMessage(id, p)
				if message == nil then
					return v
				end
				return classifyMessage(message)
			end)
			messageRowSpecsById[id] = messageRowSpecs
		end
		return messageRowSpecs
	end

	local computed = Signals.createComputed(function(p)
		local sourceIds = callback(p)

		local list = {}
		local sum = 0
		for _, sourceId in sourceIds do
			local count = #getMessageRowSpecs(sourceId)(p) -- inferred equivalent call
			if count == 0 then
				continue
			end

			if sum + count > 50 then
				break
			end
			sum += count
			table.insert(list, {
				sourceId = sourceId,
				count = count,
				sortTime = frozenSortTimes(sourceId, p),
			})
		end

		table.sort(list, function(a, b): boolean
			if a.sortTime ~= b.sortTime then
				return a.sortTime < b.sortTime
			end
			return a.sourceId < b.sourceId
		end)

		local idList = {}
		local idToHandle = {}
		for _, item in list do
			for i = 1, item.count do
				local text = `{item.sourceId}_{i}`
				table.insert(idList, text)
				idToHandle[text] = { messageId = item.sourceId, rowIndex = i }
			end
		end

		return { idList = idList, idToHandle = idToHandle }
	end)

	local computed2 = Signals.createComputed(function(p)
		return computed(p).idList
	end, Cryo.List.equals)

	local function getDisplayFromId(key: string?, p, options)
		if key == nil then
			return nil
		end
		local entry = computed(false).idToHandle[key]
		if entry == nil then
			return nil
		end
		local data = getMessageRowSpecs(entry.messageId)(p)[entry.rowIndex] -- inferred equivalent call
		if data == nil then
			return nil
		end
		return buildRowDisplay(data, resolveForRowSpec(data, p), options or {})
	end

	local function getMessageIdFromDisplayId(key: string?)
		if key == nil then
			return nil
		end
		local entry = computed(false).idToHandle[key]
		return if entry then entry.messageId else nil
	end

	return {
		getDisplayIds = computed2,
		getDisplayFromId = getDisplayFromId,
		getMessageIdFromDisplayId = getMessageIdFromDisplayId,
	}
end

return createMessageDisplayStore