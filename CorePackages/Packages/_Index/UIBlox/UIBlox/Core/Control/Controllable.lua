local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)

local ControlState = require(parent.Enum.ControlState)
local StateTable = require(parent3.StateTable.StateTable)

local Controllable = Roact.PureComponent:extend("Controllable")

function Controllable:init()
	self.isMounted = false
	local initialize = ControlState.Initialize
	self.state = { currentState = initialize }
	local text = string.format("Controllable(%s)", tostring(self))

	function self.setDisabled(disabled)
		if disabled then
			self.stateTable.events.Disable()
		else
			self.stateTable.events.Enable()
		end
	end

	self.stateTable = StateTable.new(text, initialize, {}, {
		[ControlState.Initialize] = {
			Enable = { nextState = ControlState.Default },
			Disable = { nextState = ControlState.Disabled },
		},
		[ControlState.Default] = {
			OnPressed = { nextState = ControlState.Pressed },
			StartHover = { nextState = ControlState.Hover },
			OnSelectionGained = { nextState = ControlState.Selected },
			Disable = { nextState = ControlState.Disabled },
		},
		[ControlState.Hover] = {
			OnSelectionGained = { nextState = ControlState.Selected },
			OnPressed = { nextState = ControlState.Pressed },
			EndHover = { nextState = ControlState.Default },
			Disable = { nextState = ControlState.Disabled },
		},
		[ControlState.Pressed] = {
			OnSelectionGained = { nextState = ControlState.SelectedPressed },
			OnReleased = { nextState = ControlState.Default },
			OnReleasedHover = { nextState = ControlState.Hover },
			Disable = { nextState = ControlState.Disabled },
		},
		[ControlState.Selected] = {
			OnSelectionLost = { nextState = ControlState.Default },
			OnPressed = { nextState = ControlState.SelectedPressed },
			Disable = { nextState = ControlState.Disabled },
		},
		[ControlState.SelectedPressed] = {
			OnSelectionLost = { nextState = ControlState.Default },
			OnReleased = { nextState = ControlState.Selected },
			Disable = { nextState = ControlState.Disabled },
		},
		[ControlState.Disabled] = {
			Enable = { nextState = ControlState.Default },
		},
	})

	self.stateTable:onStateChange(function(p, currentState)
		self:setState({ currentState = currentState })
		if self.props.onStateChanged then
			self.props.onStateChanged(p, currentState)
		end
	end)
end

Controllable.validateProps = t.strictInterface({
	controlComponent = t.strictInterface({
		component = t.union(t.callback, t.string, t.table),

		props = t.optional(t.table),

		children = t.optional(t.table),
	}),

	onStateChanged = t.callback,

	isDisabled = t.optional(t.boolean),

	userInteractionEnabled = t.optional(t.boolean),
})

Controllable.defaultProps = {
	userInteractionEnabled = true,
	isDisabled = false,
}

function Controllable:render()
	local controlComponent = self.props.controlComponent
	local userInteractionEnabled = self.props.userInteractionEnabled

	if self.state.currentState == ControlState.Initialize then
		return nil
	end

	local selectable = controlComponent.props and controlComponent.props.Selectable
	if selectable == nil then
		selectable = true
	end

	local joined = Cryo.Dictionary.join(self.props, controlComponent.props or {}, {
		Selectable = selectable,
		Active = not self.props.isDisabled,
		[Roact.Event.MouseEnter] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			self.stateTable.events.StartHover()
			if controlComponent.props[Roact.Event.MouseEnter] ~= nil then
				return controlComponent.props[Roact.Event.MouseEnter](...)
			end
			return nil
		end,
		[Roact.Event.MouseLeave] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			self.stateTable.events.EndHover()
			if controlComponent.props[Roact.Event.MouseLeave] ~= nil then
				return controlComponent.props[Roact.Event.MouseLeave](...)
			end
			return nil
		end,
		[Roact.Event.InputBegan] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			local input = select(2, ...)

			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
			then
				self.stateTable.events.OnPressed()
			end
			if controlComponent.props[Roact.Event.InputBegan] ~= nil then
				return controlComponent.props[Roact.Event.InputBegan](...)
			end
			return nil
		end,
		[Roact.Event.InputEnded] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			local input = select(2, ...)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				self.stateTable.events.OnReleasedHover()
			elseif
				input.UserInputType == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
				or input.UserInputType == Enum.UserInputType.MouseMovement
			then
				self.stateTable.events.OnReleased()
			end
			if controlComponent.props[Roact.Event.InputEnded] ~= nil then
				return controlComponent.props[Roact.Event.InputEnded](...)
			end
			return nil
		end,
		[Roact.Event.SelectionGained] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			self.stateTable.events.OnSelectionGained()
			if controlComponent.props[Roact.Event.SelectionGained] ~= nil then
				return controlComponent.props[Roact.Event.SelectionGained](...)
			end
			return nil
		end,
		[Roact.Event.SelectionLost] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			self.stateTable.events.OnSelectionLost()
			if controlComponent.props[Roact.Event.SelectionLost] ~= nil then
				return controlComponent.props[Roact.Event.SelectionLost](...)
			end
			return nil
		end,
		[Roact.Event.Activated] = function(...)
			if not userInteractionEnabled then
				return nil
			end
			if
				controlComponent.props[Roact.Event.Activated]
				and self.state.currentState ~= ControlState.Disabled
				and self.isMounted
			then
				return controlComponent.props[Roact.Event.Activated](...)
			end

			return nil
		end,
		[Roact.Ref] = controlComponent.props.forwardedRef,

		forwardedRef = Cryo.None,
		userInteractionEnabled = Cryo.None,
		isDisabled = Cryo.None,
		onStateChanged = Cryo.None,
		[Roact.Children] = Cryo.None,
		controlComponent = Cryo.None,
	})

	return Roact.createElement(controlComponent.component, joined, controlComponent.children)
end

function Controllable:didMount()
	self.isMounted = true
	self.setDisabled(self.props.isDisabled)
end

function Controllable:didUpdate(p)
	if self.props.isDisabled ~= p.isDisabled then
		self.setDisabled(self.props.isDisabled)
	end
end

function Controllable:willUnmount()
	self.isMounted = false
end

return Controllable