local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local FriendsChatFocus = require(parent.FriendsChat.FriendsChatFocus)
local GetFocusNavigationStore = require(ExpChat.Stores.GetFocusNavigationStore)
local TabTypes = ExpChatShared.TabTypes

local function neverOpen(): boolean
	return false
end

local v = {
	canOpenChat = neverOpen,
	focus = function(_)
		GetFocusNavigationStore(false).requestChatInputBarFocus()
		return Enum.ContextActionResult.Sink
	end,
}

local focuses = {
	canOpenChat = FriendsChatFocus.canFocus,
	focus = function(p)
		return FriendsChatFocus.focus(p.keyCode)
	end,
}

local function getTabShortcutBehavior(kind: string)
	if kind == "FriendsChat" then
		return focuses
	elseif kind == "TextChat" then
		return v
	elseif kind == "UniverseChat" then
		return v
	end
	return TabTypes.unreachable(kind)
end

return getTabShortcutBehavior