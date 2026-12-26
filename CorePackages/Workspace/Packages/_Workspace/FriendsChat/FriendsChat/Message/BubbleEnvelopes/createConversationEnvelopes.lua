local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Signals = require(parent.Signals)
local MessageEnvelopeModel = require(parent.ChatUIPrimitives.MessageEnvelopeModel)
local GetConversationMessageStore = require(parent.AppChat.GetConversationMessageStore)

local NameInfo = require(script.Parent.Parent.MessageDisplayStore.NameInfo)
local createFrozenSortTimes = require(script.Parent.Parent.MessageDisplayStore.createFrozenSortTimes)
local resolveNameInfos = require(script.Parent.Parent.MessageDisplayStore.resolveNameInfos)
local getLocalUserId = require(script.Parent.Parent.Parent.Utils.getLocalUserId)
local useLocalize = require(script.Parent.Parent.Parent.Utils.useLocalize)
local buildMessageEnvelopes = require(script.Parent.buildMessageEnvelopes)
local getReplyQuote = require(script.Parent.getReplyQuote)

local v = table.freeze({})

local function currentUnixMilliseconds()
	return DateTime.now().UnixTimestampMillis
end

local function isSameNameInfo(a, b): boolean
	return a.name == b.name and a.username == b.username
end

local function createConversationEnvelopes(callback, data)
	local dict = {}
	local frozenSortTimes = createFrozenSortTimes({ now = data.now or currentUnixMilliseconds })

	local dict2 = {}
	local function getNameInfo(sender_user_id: number) -- 1 equivalent call inferred from this helper
		local entry = dict2[sender_user_id]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			return resolveNameInfos({ sender_user_id }, p)[sender_user_id] or {
				name = nil,
				username = nil,
			}
		end, isSameNameInfo)
		dict2[sender_user_id] = computed
		return computed
	end

	local function getMessageEnvelopes(key: string) -- 1 equivalent call inferred from this helper
		local entry = dict[key]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			local conversationMessageStore = GetConversationMessageStore(p)
			local message = conversationMessageStore.getMessage(key, p)
			if message == nil then
				return v
			end

			local sender_user_ids = {}
			if message.sender_user_id ~= nil then
				table.insert(sender_user_ids, message.sender_user_id)
			end
			local replies_to = message.replies_to
			local replyQuote
			if replies_to ~= nil then
				if replies_to.sender_user_id ~= nil then
					table.insert(sender_user_ids, replies_to.sender_user_id)
				end
				local message2 = if replies_to.id then conversationMessageStore.getMessage(replies_to.id, p) else nil
				replyQuote = getReplyQuote(replies_to, message2)
			end

			local namesByUserId = {}
			for _, sender_user_id in sender_user_ids do
				namesByUserId[sender_user_id] = getNameInfo(sender_user_id)(p) -- inferred equivalent call
			end
			return buildMessageEnvelopes(message, {
				localUserId = getLocalUserId(),
				namesByUserId = namesByUserId,
				sentAtUnixMilliseconds = frozenSortTimes(key, p),
				replyQuote = replyQuote,
				isGroup = data.getIsGroup(p),
				localize = data.localize,
			})
		end)
		dict[key] = computed
		return computed
	end

	local computed = Signals.createComputed(function(p)
		local result = {}
		local count = 0
		for _, v in callback(p) do
			if data.maxMessages > 0 and count >= data.maxMessages then
				break
			end
			local result2 = getMessageEnvelopes(v)(p) -- inferred equivalent call
			if #result2 > 0 then
				count += 1
				for _, v2 in result2 do
					table.insert(result, v2)
				end
			end
		end
		return result
	end)

	return { getEnvelopes = computed }
end

return { create = createConversationEnvelopes }