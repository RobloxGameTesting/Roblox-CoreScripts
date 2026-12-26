local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local GetConversationMessageStore = require(parent.AppChat.GetConversationMessageStore)

local function messageSortTime(message) -- 1 equivalent call inferred from this helper
	local created_at = if message then message.created_at else nil
	if created_at == nil then
		return math.huge
	end
	local dateTime = DateTime.fromIsoDate(created_at)
	if dateTime then
		return dateTime.UnixTimestampMillis
	end
	local number = tonumber(created_at)
	if number then
		return number * 1000
	end
	return math.huge
end

local function createFrozenSortTimes(p)
	local dict = {}
	local now = if p ~= nil then p.now else nil

	return function(key: string, p)
		local entry = dict[key]
		if entry ~= nil then
			return entry
		end
		local message = GetConversationMessageStore(p).getMessage(key, p)
		if message == nil then
			return math.huge
		end
		local result = messageSortTime(message) -- inferred equivalent call
		if result == math.huge and now ~= nil then
			result = now()
		end
		dict[key] = result
		return result
	end
end

return createFrozenSortTimes