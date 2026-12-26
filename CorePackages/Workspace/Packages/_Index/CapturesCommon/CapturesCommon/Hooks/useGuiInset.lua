local parent = script.Parent.Parent
local parent2 = parent.Parent

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent2.React)
local ReactUtils = require(parent2.ReactUtils)

local useEventConnection = ReactUtils.useEventConnection

local function fn() -- 2 equivalent calls inferred from this helper
	local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
	return {
		bottom = bottomRightInset.Y,
		left = topLeftInset.X,
		right = bottomRightInset.X,
		top = topLeftInset.Y,
	}
end

return function()
	local state, setState = React.useState(fn()) -- inferred equivalent call

	local function fn2()
		setState(fn()) -- inferred equivalent call
	end

	useEventConnection(GuiService.SafeZoneOffsetsChanged, fn2)
	useEventConnection(UserInputService:GetPropertyChangedSignal("BottomBarSize"), fn2)
	useEventConnection(UserInputService:GetPropertyChangedSignal("RightBarSize"), fn2)

	return state
end