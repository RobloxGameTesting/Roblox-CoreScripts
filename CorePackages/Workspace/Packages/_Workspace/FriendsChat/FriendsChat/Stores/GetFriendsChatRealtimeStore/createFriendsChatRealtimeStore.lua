local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, fn = createSignal(false)
	local signal2, fn2 = createSignal(nil)

	local signal3, fn3 = createSignal({})

	local function markFriendsTabEntered()
		fn(true)
	end

	local function setActiveConversationId(activeConversationId: string?)
		fn2(activeConversationId)
	end

	local function addLocalUnread(key: string)
		fn3(function(dict)
			if dict[key] then
				return dict
			end
			local clone = table.clone(dict)
			clone[key] = true
			return clone
		end)
	end

	local function clearLocalUnread()
		fn3(function(items)
			if next(items) == nil then
				return items
			end
			return {}
		end)
	end

	return {
		getHasEnteredFriendsTab = signal,
		getActiveConversationId = signal2,
		getLocalUnreadConversationIds = signal3,
		markFriendsTabEntered = markFriendsTabEntered,
		setActiveConversationId = setActiveConversationId,
		addLocalUnread = addLocalUnread,
		clearLocalUnread = clearLocalUnread,
	}
end