local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local GetFriendsChatNavigationStore = require(FriendsChat.Stores.GetFriendsChatNavigationStore)
local FFlagFriendsChatConversationListFocusNav = require(parent.SharedFlags).FFlagFriendsChatConversationListFocusNav

local function useFocusInputBarOnWindowEnter(a, b)
	local focusNavigation = React.useContext(ReactFocusNavigation.FocusNavigationContext)
	React.useEffect(function()
		if not FFlagFriendsChatConversationListFocusNav or focusNavigation == nil then
			return
		end
		local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
		local function isInsideWindow(instance): boolean -- 2 equivalent calls inferred from this helper
			if instance == nil then
				return false
			end
			local current = a.current
			local current2 = b.current
			return current ~= nil and instance:IsDescendantOf(current)
				or current2 ~= nil and instance:IsDescendantOf(current2)
		end
		local v = focusNavigation.focusedGuiObject:getValue()
		local result = focusNavigation.focusedGuiObject:subscribe(function(instance)
			if isInsideWindow(instance) and v ~= nil and not isInsideWindow(v) then -- inferred equivalent call
				friendsChatNavigationStore.requestFocusInputBar()
			end
			v = instance
		end)
		return function()
			result:unsubscribe()
		end
	end, { focusNavigation })
end

return useFocusInputBarOnWindowEnter