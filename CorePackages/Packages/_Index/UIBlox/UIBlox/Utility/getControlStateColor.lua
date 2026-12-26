local parent = script.Parent
local parent2 = parent.Parent

local ControlState = require(parent2.Core.Control.Enum.ControlState)
local StyleTypes = require(parent2.App.Style.StyleTypes)

return function(p, props)
	if p == ControlState.Initialize then
		return props.Initialize
	elseif p == ControlState.Default then
		return props.Default
	elseif p == ControlState.Pressed then
		return props.Pressed
	elseif p == ControlState.Hover then
		return props.Hover
	elseif p == ControlState.Selected then
		return props.Selected
	elseif p == ControlState.SelectedPressed then
		return props.SelectedPressed
	elseif p == ControlState.Disabled then
		return props.Disabled
	end
	return nil
end