local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Signals = require(parent.Signals)
local InExperienceAppChatModal = require(parent.AppChat.InExperienceAppChatModal)
local GetFriendsTabVisibilityStore = require(script.Parent.Parent.GetFriendsTabVisibilityStore)

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

return function()
	local signal, fn = createSignal(0)

	local v = 0
	local flag = false

	local computed = createComputed(function(p)
		if not GetFriendsTabVisibilityStore(p).getIsFriendsTabVisible(p) then
			return 0
		end
		return signal(p)
	end)

	local function establishBaseline(unreadCount: number) -- 1 equivalent call inferred from this helper
		flag = true
		v = unreadCount
		fn(0)
	end

	local function recordCanonicalCount(p: number)
		if flag and GetFriendsTabVisibilityStore(false).getIsFriendsTabVisible(false) then
			local difference = p - v
			if difference > 0 then
				fn(signal(false) + difference)
			end
		end
		v = p
	end

	local function clearDisplayCount()
		fn(0)
	end

	local default = InExperienceAppChatModal.default

	if default.hasReceivedInitialUnreadCount then
		establishBaseline(default.unreadCount or 0) -- inferred equivalent call
	end

	default.initialUnreadCountSignal.Event:Connect(establishBaseline)
	default.unreadCountSignal.Event:Connect(recordCanonicalCount)

	return {
		getUnreadCountToDisplay = computed,
		clearDisplayCount = clearDisplayCount,
	}
end