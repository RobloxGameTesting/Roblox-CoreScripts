local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppNavBar = require(parent.AppNavBar)
local React = require(parent.React)
local VisibilityControl = AppNavBar.VisibilityControl

local FFlagAppIaScrollAway = require(parent.SharedFlags).FFlagAppIaScrollAway

local function getScrollAwayHeaderPosition(x: number, flag: boolean?)
	if not FFlagAppIaScrollAway or flag or not AppNavBar.getScrollAwayEnabled() then
		return nil
	end
	return VisibilityControl.getHeaderBinding():map(function(value: number): UDim2
		local yOffset = (value - 1) * (x + 36)
		return UDim2.new(0, 0, 0, yOffset)
	end)
end

return getScrollAwayHeaderPosition