local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local ExpChatShared = require(parent.ExpChatShared)

local ClientAppLoaded = ExpChatShared.Actions.ClientAppLoaded
local LastInputTypeChanged = require(ExpChat.Actions.LastInputTypeChanged)

return Rodux.createReducer(false, {
	[ClientAppLoaded.name] = function(_: boolean, p)
		return p.isTouchEnabled
	end,
	[LastInputTypeChanged.name] = function(flag: boolean, p): boolean
		if p.lastInputTypeUsed == Enum.UserInputType.Touch then
			return true
		elseif p.lastInputTypeUsed == Enum.UserInputType.Keyboard then
			return false
		end
		return flag
	end,
})