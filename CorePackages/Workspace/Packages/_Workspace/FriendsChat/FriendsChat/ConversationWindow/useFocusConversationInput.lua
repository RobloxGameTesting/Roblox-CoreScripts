local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local ChatUIPrimitives = require(parent.ChatUIPrimitives)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local getFirstFocusableDescendant = FocusNavigationUtils.getFirstFocusableDescendant
local FFlagFriendsChatConversationListFocusNav = require(parent.SharedFlags).FFlagFriendsChatConversationListFocusNav

local function useFocusConversationInput(input, flag: boolean, p)
	local focusInputBar = ChatUIPrimitives.Hooks.useFocusInputBar()
	local focus = focusInputBar.focus
	if FFlagFriendsChatConversationListFocusNav then
		local focusGuiObject = useFocusGuiObject()

		focus = React.useCallback(function()
			if not flag then
				local current = if p ~= nil then p.current else nil
				local current2 = if input ~= nil then input.current else nil
				if current == nil and current2 ~= nil then
					current = getFirstFocusableDescendant(current2)
				end
				if current ~= nil then
					focusGuiObject(current)
				end
				return
			end

			focusInputBar.focus()
		end, { flag, focusInputBar.focus, focusGuiObject, input, p })
	end

	return {
		ref = focusInputBar.ref,
		focus = focus,
	}
end

return useFocusConversationInput