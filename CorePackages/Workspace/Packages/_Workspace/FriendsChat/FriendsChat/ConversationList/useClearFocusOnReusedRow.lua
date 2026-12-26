local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FocusNavigationContext = ReactFocusNavigation.FocusNavigationContext

local function noop() end

local function useClearFocusOnReusedRow(p, p2)
	local focusNavigation = React.useContext(FocusNavigationContext)

	React.useEffect(function()
		if focusNavigation == nil then
			return nil
		end
		local focusNavigation2 = focusNavigation
		local fn = noop

		local function onFocusChanged(value)
			if value == nil then
				return
			end
			fn()
			fn = noop
			local current = p.current
			local conversationId = if current ~= nil then current.getConversationId(value) else nil
			if current == nil or conversationId == nil then
				return
			end
			p2.current = nil
			fn = current.onRowReused(value, function()
				fn()
				fn = noop
				local value2 = focusNavigation2.focusedGuiObject:getValue()
				if value2 ~= value and value2 ~= nil then
					return
				end
				p2.current = conversationId
				if value2 == value then
					focusNavigation2:focusGuiObject(nil, false)
				end
			end)
		end

		local result = focusNavigation2.focusedGuiObject:subscribe(onFocusChanged)
		onFocusChanged(focusNavigation2.focusedGuiObject:getValue())
		return function()
			result:unsubscribe()
			fn()
		end
	end, { focusNavigation, p, p2 })
end

return useClearFocusOnReusedRow