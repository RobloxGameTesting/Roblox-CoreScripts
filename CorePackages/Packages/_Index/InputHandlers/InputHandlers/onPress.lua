local parent = script.Parent.Parent
local FocusNavigation = require(parent.FocusNavigation)

local handleInput = require(script.Parent.handleInput)

local function onPress(onPress2)
	return handleInput({ onPress = onPress2 })
end

return onPress