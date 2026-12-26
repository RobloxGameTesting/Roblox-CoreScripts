local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InternalInputGroup = require(Foundation.Components.InternalInputGroup)
local RadioGroupContext = require(script.Parent.RadioGroupContext)

local InputSize = require(Foundation.Enums.InputSize)

local InputPlacement = require(Foundation.Enums.InputPlacement)

local v = {
	size = InputSize.Medium,
	placement = InputPlacement.Start,
	Selectable = true,
	testId = "--foundation-radio-group",
}

local function RadioGroup(p, ref)
	local result = withDefaults(p, v)
	local state, setState = React.useState(result.value)

	React.useEffect(function()
		if result.value ~= nil then
			setState(result.value)
		end
	end, { result.value })

	local onValueChanged = React.useCallback(function(p: string)
		setState(p)
		result.onValueChanged(p)
	end, { setState, result.onValueChanged })

	local value = React.useMemo(function()
		return {
			value = state,
			onValueChanged = onValueChanged,
			Selectable = result.Selectable,
			testId = result.testId,
		}
	end, { state, onValueChanged, result.Selectable, result.testId })
	return (React.createElement(
		InternalInputGroup,
		withCommonProps(result, {
			size = result.size,
			placement = result.placement,
			legend = result.legend,
			ref = ref,
		}),
		{
			RadioGroupContext = React.createElement(RadioGroupContext.Provider, { value = value }, result.children),
		}
	))
end

return React.memo(React.forwardRef(RadioGroup))