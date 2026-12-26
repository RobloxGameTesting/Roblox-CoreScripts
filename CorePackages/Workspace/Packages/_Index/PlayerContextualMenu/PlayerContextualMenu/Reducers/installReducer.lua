local PlayerContextualMenu = script:FindFirstAncestor("PlayerContextualMenu")
local parent = PlayerContextualMenu.Parent
local Rodux = require(parent.Rodux)
local UserBlocking = require(PlayerContextualMenu.Rodux.UserBlocking)

local FFlagUserBlockingApiPlayerContextMenuEnabled = require(PlayerContextualMenu.Flags.FFlagUserBlockingApiPlayerContextMenuEnabled)

return function()
	return Rodux.combineReducers({
		IsBlockedByMe =
			if not FFlagUserBlockingApiPlayerContextMenuEnabled then require(script.Parent.IsBlockedByMe) else nil,

		UserBlocking = if FFlagUserBlockingApiPlayerContextMenuEnabled then UserBlocking.installReducer() else nil,
	})
end