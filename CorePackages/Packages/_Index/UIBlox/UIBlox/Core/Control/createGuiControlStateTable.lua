local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local ControlState = require(parent.Enum.ControlState)
local ControlStateEvent = require(parent.Enum.ControlStateEvent)

local StateTable = require(parent3.StateTable.StateTable)

local function createGuiControlStateTable(callback)
	local guiStateTable = StateTable.new("GuiStateTable", ControlState.Initialize, {}, {
		[ControlState.Initialize] = {
			[ControlStateEvent.Idle] = { nextState = ControlState.Default },
			[ControlStateEvent.Enabled] = { nextState = ControlState.Default },
			[ControlStateEvent.Disabled] = { nextState = ControlState.Disabled },
		},
		[ControlState.Default] = {
			[ControlStateEvent.PrimaryPressed] = { nextState = ControlState.Pressed },
			[ControlStateEvent.PointerHover] = { nextState = ControlState.Hover },
			[ControlStateEvent.SelectionGained] = { nextState = ControlState.Selected },
			[ControlStateEvent.Disabled] = { nextState = ControlState.Disabled },
		},
		[ControlState.Hover] = {
			[ControlStateEvent.SelectionGained] = { nextState = ControlState.Selected },
			[ControlStateEvent.PrimaryPressed] = { nextState = ControlState.Pressed },
			[ControlStateEvent.PointerHoverEnd] = { nextState = ControlState.Default },
			[ControlStateEvent.Disabled] = { nextState = ControlState.Disabled },
		},
		[ControlState.Pressed] = {
			[ControlStateEvent.SelectionGained] = { nextState = ControlState.SelectedPressed },
			[ControlStateEvent.PrimaryReleasedHover] = { nextState = ControlState.Hover },
			[ControlStateEvent.PrimaryReleased] = { nextState = ControlState.Default },
			[ControlStateEvent.Disabled] = { nextState = ControlState.Disabled },
		},
		[ControlState.Selected] = {
			[ControlStateEvent.SelectionLost] = { nextState = ControlState.Default },
			[ControlStateEvent.PrimaryPressed] = { nextState = ControlState.SelectedPressed },
			[ControlStateEvent.Disabled] = { nextState = ControlState.Disabled },
		},
		[ControlState.SelectedPressed] = {
			[ControlStateEvent.SelectionLost] = { nextState = ControlState.Default },
			[ControlStateEvent.PrimaryReleasedHover] = { nextState = ControlState.Selected },
			[ControlStateEvent.PrimaryReleased] = { nextState = ControlState.Selected },
			[ControlStateEvent.Disabled] = { nextState = ControlState.Disabled },
		},
		[ControlState.Disabled] = {
			[ControlStateEvent.Enabled] = { nextState = ControlState.Default },
		},
	})
	guiStateTable:onStateChange(callback)

	return guiStateTable
end

return createGuiControlStateTable