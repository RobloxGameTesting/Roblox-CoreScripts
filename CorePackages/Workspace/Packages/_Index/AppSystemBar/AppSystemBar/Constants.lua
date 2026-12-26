local AppSystemBar = script:FindFirstAncestor("AppSystemBar")
local parent = AppSystemBar.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagShrinkAppNavBar = SharedFlags.FFlagShrinkAppNavBar

return {
	TOP_BAR_SIZE = 64,
	BOTTOM_BAR_SIZE = if FFlagShrinkAppNavBar then 52 else 64,
	GAMEPAD_BOTTOM_BAR_SIZE = 72,
}