local FriendsChat = script:FindFirstAncestor("FriendsChat")
local GetFriendsChatNavigationStore = require(FriendsChat.Stores.GetFriendsChatNavigationStore)

local FFlagFriendsChatConversationListFocusNav = require(FriendsChat.Parent.SharedFlags).FFlagFriendsChatConversationListFocusNav

local function getActiveConversationId(friendsChatNavigationStore) -- 2 equivalent calls inferred from this helper
	if FFlagFriendsChatConversationListFocusNav then
		return friendsChatNavigationStore.getEffectiveConversationId(false)
	end
	return friendsChatNavigationStore.getSelectedConversationId(false)
end

local function canFocus(): boolean
	if FFlagFriendsChatConversationListFocusNav then
		return true
	end
	return getActiveConversationId(GetFriendsChatNavigationStore(false)) ~= nil -- inferred equivalent call
end

local function focus(_)
	local friendsChatNavigationStore = GetFriendsChatNavigationStore(false)
	if FFlagFriendsChatConversationListFocusNav then
		if getActiveConversationId(friendsChatNavigationStore) ~= nil then -- inferred equivalent call
			friendsChatNavigationStore.requestFocusInputBar()
		else
			friendsChatNavigationStore.requestFocusConversationList()
		end
		return nil
	end

	if friendsChatNavigationStore.getSelectedConversationId(false) == nil then
		return Enum.ContextActionResult.Pass
	end
	if friendsChatNavigationStore.getIsInputBarFocused(false) then
		return Enum.ContextActionResult.Pass
	end
	friendsChatNavigationStore.requestFocusInputBar()
	return Enum.ContextActionResult.Sink
end

return {
	canFocus = canFocus,
	focus = focus,
}