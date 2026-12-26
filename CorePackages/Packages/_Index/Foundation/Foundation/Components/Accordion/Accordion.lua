local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local AccordionContext = require(script.Parent.AccordionContext)
local useAccordion = require(script.Parent.useAccordion)

local InputPlacement = require(Foundation.Enums.InputPlacement)
local InputSize = require(Foundation.Enums.InputSize)

local v = {
	chevronPosition = InputPlacement.End,
	isContained = false,
	size = InputSize.Medium,
	width = UDim.new(1, 0),
	testId = "--foundation-accordion",
}

local function Accordion(p, ref)
	local result = withDefaults(p, v)

	local value = React.useMemo(
		function()
			return {
				onAccordionItemActivated = result.onActivated,
				itemSize = result.size,
				isContained = result.isContained,
				chevronPosition = result.chevronPosition,
				testId = result.testId,
			}
		end,
		{
			result.onActivated,
			result.size,
			result.isContained,
			result.chevronPosition,
			result.testId,
		}
	)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = "col flex-y-evenly auto-y",
			Size = UDim2.new(result.width, UDim.new(0, 0)),
			ref = ref,
		}),
		{
			AccordionContext = React.createElement(AccordionContext.Provider, { value = value }, result.children),
		}
	)
end

return React.memo(React.forwardRef(Accordion))