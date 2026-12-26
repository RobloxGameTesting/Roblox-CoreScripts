local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local ControlState = require(Foundation.Enums.ControlState)
local ControlStateEvent = require(Foundation.Enums.ControlStateEvent)
local React = require(parent.React)
local Types = require(Foundation.Components.Types)

local byGuiState = {
	[Enum.GuiState.Idle] = ControlState.Default,
	[Enum.GuiState.Hover] = ControlState.Hover,
	[Enum.GuiState.Press] = ControlState.Pressed,
	[Enum.GuiState.NonInteractable] = ControlState.Disabled,
}

local function assignRef(callback, current) -- 1 equivalent call inferred from this helper
	if typeof(callback) == "function" then
		callback(current)
	elseif callback ~= nil then
		callback.current = current
	end
end

local function setControlState(current, controlState) -- 4 equivalent calls inferred from this helper
	if current.isSelected then
		if controlState == ControlState.Default or controlState == ControlState.Hover then
			controlState = ControlState.Selected
		elseif controlState == ControlState.Pressed then
			controlState = ControlState.SelectedPressed
		end
	end

	if current.controlState == controlState then
		return
	end

	current.controlState = controlState

	if current.onStateChanged ~= nil then
		current.onStateChanged(controlState)
	end
end

local function useGuiControlState(callback, onStateChanged)
	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = {
			isSelected = false,
			controlState = ControlState.Initialize,
			onStateChanged = onStateChanged,
			connections = nil,
		}
	end

	ref.current.onStateChanged = onStateChanged

	return React.useCallback(function(instance)
		local current = ref.current
		assignRef(callback, instance) -- inferred equivalent call

		local connections = current.connections
		if connections ~= nil then
			for _, connection in connections do
				connection:Disconnect()
			end
			current.connections = nil
		end

		if instance == nil then
			return
		end

		setControlState(current, byGuiState[instance.GuiState]) -- inferred equivalent call

		current.connections = {
			instance:GetPropertyChangedSignal("GuiState"):Connect(function()
				setControlState(current, byGuiState[instance.GuiState]) -- inferred equivalent call
			end),

			instance.SelectionGained:Connect(function()
				current.isSelected = true
				setControlState(current, current.controlState) -- inferred equivalent call
			end),
			instance.SelectionLost:Connect(function()
				current.isSelected = false
				setControlState(current, current.controlState) -- inferred equivalent call
			end),
		}
	end, { callback })
end

return useGuiControlState