local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local InternalInputGroup = require(Foundation.Components.InternalInputGroup)
local Types = require(Foundation.Components.Types)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = { testId = "--foundation-checkbox-group" }

local function CheckboxGroup(p, ref)
	local result = withDefaults(p, v)

	return React.createElement(
		InternalInputGroup,
		withCommonProps(result, {
			legend = result.legend,
			size = result.size,
			placement = result.placement,
			ref = ref,
		}),
		result.children
	)
end

return React.memo(React.forwardRef(CheckboxGroup))