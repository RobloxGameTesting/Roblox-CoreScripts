local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Orientation = require(Foundation.Enums.Orientation)

local OptionSelectorGroupSize = require(Foundation.Enums.OptionSelectorGroupSize)

local FillBehavior = require(Foundation.Enums.FillBehavior)

local InputLabel = require(Foundation.Components.InputLabel)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local OptionSelectorGroupContext = require(script.Parent.OptionSelectorGroupContext)
local useOptionSelectorGroupVariants = require(script.Parent.useOptionSelectorGroupVariants)

local v = {
	orientation = Orientation.Vertical,
	size = OptionSelectorGroupSize.Medium,
	Selectable = true,
	testId = "--foundation-option-selector-group",
}

local function OptionSelectorGroupInner(props)
	local props2 = props.props
	local tokens = useTokens()

	local optionSelectorGroupVariants = useOptionSelectorGroupVariants(
		tokens,
		props2.size or OptionSelectorGroupSize.Medium,
		props2.orientation
	)

	local value = React.useMemo(
		function()
			return {
				value = props.value,
				onValueChanged = props.onValueChanged,
				orientation = props2.orientation,
				Selectable = props2.Selectable,
				testId = props2.testId,

				size = props.sizeOverride,

				fillBehavior = props.fillBehaviorOverride,
			}
		end,
		{
			props.value,
			props.onValueChanged,
			props2.orientation,
			props2.Selectable,
			props2.testId,
			props.sizeOverride,
			props.fillBehaviorOverride,
		}
	)

	return React.createElement(
		View,
		withCommonProps(props2, {
			tag = optionSelectorGroupVariants.container.tag,
			ref = props.ref,
		}),
		{
			Legend = if props2.legend ~= nil
				then React.createElement(InputLabel, {
					Text = props2.legend,
					size = optionSelectorGroupVariants.legend.size,
					LayoutOrder = 1,
					testId = `{props2.testId}--legend`,
				})
				else nil,

			List = React.createElement(View, {
				tag = optionSelectorGroupVariants.list.tag,
				LayoutOrder = 2,
				testId = `{props2.testId}--list`,
			}, {
				OptionSelectorGroupContext = React.createElement(
					OptionSelectorGroupContext.Provider,
					{ value = value },
					props2.children
				),
			}),
		}
	)
end

local function OptionSelectorGroup(props, ref)
	local props2 = withDefaults(props, v)
	local state, setState = React.useState(props2.value)

	React.useEffect(function()
		if props2.value ~= nil then
			setState(props2.value)
		end
	end, { props2.value })

	local onValueChanged = React.useCallback(function(p: string)
		setState(p)
		props2.onValueChanged(p)
	end, { setState, props2.onValueChanged })
	return (React.createElement(OptionSelectorGroupInner, {
		props = props2,
		sizeOverride = props.size,
		fillBehaviorOverride = props.fillBehavior,
		value = state,
		onValueChanged = onValueChanged,
		ref = ref,
	}))
end

return React.memo(React.forwardRef(OptionSelectorGroup))