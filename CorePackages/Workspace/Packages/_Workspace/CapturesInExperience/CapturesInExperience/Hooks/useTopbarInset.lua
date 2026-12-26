local parent = script.Parent.Parent
local parent2 = parent.Parent
local ReactUtils = require(parent2.ReactUtils)

local GuiService = game:GetService("GuiService")

local React = require(parent2.React)

local useEventConnection = ReactUtils.useEventConnection

return function()
	local state, setState = React.useState(GuiService.TopbarInset)

	useEventConnection(GuiService:GetPropertyChangedSignal("TopbarInset"), function()
		setState(GuiService.TopbarInset)
	end)

	return state
end