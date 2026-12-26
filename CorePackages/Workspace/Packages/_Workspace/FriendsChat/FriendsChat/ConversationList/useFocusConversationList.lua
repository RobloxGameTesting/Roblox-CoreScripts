local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local useStableSignal = require(parent.ChatUIPrimitives).Hooks.useStableSignal
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local useContainerFocusBehavior = ReactFocusNavigation.useContainerFocusBehavior

local FFlagFriendsChatConversationListFocusNav = require(parent.SharedFlags).FFlagFriendsChatConversationListFocusNav

local FFlagFriendsChatUseViewRecyclerConversationList = require(FriendsChat.Flags.FFlagFriendsChatUseViewRecyclerConversationList)
local useConsumeFocusConversationListRequest = require(script.Parent.useConsumeFocusConversationListRequest)
local useFocusRecycledConversationList = require(script.Parent.useFocusRecycledConversationList)

local function useFocusConversationList(callback, p: string?)
	local containerFocusBehavior
	local v
	local focusRecycledConversationList
	if FFlagFriendsChatConversationListFocusNav then
		local focusGuiObject = useFocusGuiObject()

		local stableSignal, v2 = useStableSignal(nil)
		v = v2

		local callback2 = React.useCallback(function(p)
			callback(false).resetAllTransparency()
			focusGuiObject(p)
		end, { callback, focusGuiObject })

		useConsumeFocusConversationListRequest(stableSignal, callback2)

		local fn
		if FFlagFriendsChatUseViewRecyclerConversationList then
			focusRecycledConversationList, fn = useFocusRecycledConversationList(p, callback2)
		end

		local result = React.useMemo(function()
			return {
				getTargets = function()
					if fn ~= nil then
						return fn()
					end
					local result = stableSignal(false)
					return if result ~= nil then { result } else {}
				end,
			}
		end, { stableSignal, fn })

		containerFocusBehavior = useContainerFocusBehavior(result, nil)
	end
	return containerFocusBehavior, v, focusRecycledConversationList
end

return useFocusConversationList