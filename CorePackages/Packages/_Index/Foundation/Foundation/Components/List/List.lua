local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local InputSize = require(Foundation.Enums.InputSize)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ListContext = require(script.Parent.ListContext)

local options = {
	hasDivider = { hasDivider = true, isInset = true },
	isContained = { isContained = false, hasMargin = true },
	testId = "--foundation-list",
}

local function List(p, ref)
	local result = withDefaults(p, options)

	local hasDivider = if type(result.hasDivider) == "boolean" then result.hasDivider else result.hasDivider.hasDivider
	local lastLayoutOrder = 0
	if hasDivider then
		React.Children.forEach(result.children, function(child)
			if child and child.props and child.props.LayoutOrder then
				lastLayoutOrder = math.max(lastLayoutOrder, child.props.LayoutOrder)
			end
		end)
	end

	local isContained =
		if type(result.isContained) == "boolean" then result.isContained else result.isContained.isContained

	local hasMargin = if isContained then true else type(result.isContained) ~= "table" or result.isContained.hasMargin
	local isInset = if type(result.hasDivider) == "boolean" then result.hasDivider else result.hasDivider.isInset

	local value = React.useMemo(
		function()
			return {
				hasDivider = result.hasDivider,
				isContained = isContained,
				isInset = isInset,
				hasMargin = hasMargin,
				lastLayoutOrder = lastLayoutOrder,
				size = result.size,
				testId = result.testId,
			}
		end,
		{
			hasDivider,
			isContained,
			isInset,
			hasMargin,
			lastLayoutOrder,
			result.size,
			result.testId,
		}
	)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = {
				["col size-full-0 auto-y"] = true,
				["stroke-default radius-large"] = isContained,
			},
			ref = ref,
		}),
		{
			ListContext = React.createElement(ListContext.Provider, { value = value }, result.children),
		}
	)
end

return React.memo(React.forwardRef(List))