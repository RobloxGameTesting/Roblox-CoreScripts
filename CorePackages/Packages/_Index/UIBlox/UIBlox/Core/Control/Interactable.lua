local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Foundation = require(parent4.Foundation)

local ControlState = require(parent2.Control.Enum.ControlState)
local useGuiControlState = require(parent2.Control.Hooks.useGuiControlState)

local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)

local stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function Interactable(props, ref)
	local clone = table.clone(props)
	clone.isDisabled = clone.isDisabled or clone.userInteractionEnabled == false
	clone.userInteractionEnabled = nil
	clone.ref = ref
	clone.component = clone.component or ImageSetComponent.Button
	clone.stateLayer = stateLayer

	local ref2 = React.useRef(ControlState.Initialize)
	if props.onStateChanged then
		function clone.onStateChanged(current)
			local current2 = ControlState[current]
			props.onStateChanged(ref2.current, current2)
			ref2.current = current2
		end
	end

	return React.createElement(Foundation.UNSTABLE.Interactable, clone)
end

return (React.forwardRef(Interactable))