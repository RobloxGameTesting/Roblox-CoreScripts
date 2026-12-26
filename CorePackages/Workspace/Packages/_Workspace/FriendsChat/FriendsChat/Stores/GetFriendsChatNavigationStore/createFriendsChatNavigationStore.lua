local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local GetConversationStore = require(parent.AppChat.GetConversationStore)

return function()
	local signal, setSelectedConversationId = createSignal(nil)

	local signal2, fn = createSignal(nil)

	local signal3, fn2 = createSignal(nil)
	local signal4, setInputBarFocused = createSignal(false)
	local computed = Signals.createComputed(function(p)
		local result = signal(p)
		if result == nil then
			return nil
		end
		local conversation = GetConversationStore(p).getConversation(result, p)
		return if conversation ~= nil then result else nil
	end)
	local v
	local effect = Signals.createEffect(function(p)
		local result = signal(p)
		local result2 = computed(p)
		if result2 ~= nil then
			v = result2
		elseif result ~= nil and result == v then
			v = nil
			setSelectedConversationId(nil)
		else
			v = nil
		end
	end)

	return {
		getSelectedConversationId = signal,
		getEffectiveConversationId = computed,
		setSelectedConversationId = setSelectedConversationId,
		getFocusInputBarRequestTime = signal2,
		requestFocusInputBar = function(p: number?)
			fn(p or os.clock())
		end,
		clearFocusInputBarRequest = function()
			fn(nil)
		end,
		getConversationListFocusRequestTime = signal3,
		requestFocusConversationList = function(p: number?)
			fn2(p or os.clock())
		end,
		clearConversationListFocusRequest = function()
			fn2(nil)
		end,
		getIsInputBarFocused = signal4,
		setInputBarFocused = setInputBarFocused,
		cleanup = effect,
	}
end