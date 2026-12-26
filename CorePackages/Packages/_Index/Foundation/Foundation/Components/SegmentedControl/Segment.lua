local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)

local Icon = require(Foundation.Components.Icon)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local FillBehavior = require(Foundation.Enums.FillBehavior)
local Flags = require(Foundation.Utility.Flags)
local IconSize = require(Foundation.Enums.IconSize)
local InputSize = require(Foundation.Enums.InputSize)
local SegmentedControlVariant = require(Foundation.Enums.SegmentedControlVariant)

local devAssert = require(Foundation.Utility.devAssert)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local useSegmentedControlVariants = require(script.Parent.useSegmentedControlVariants)

local function Segment(props, ref)
	local variant = if Flags.FoundationSegmentedControlBeta then props.variant else nil

	local fillBehavior = if Flags.FoundationSegmentedControlBeta then props.fillBehavior else nil
	local tokens = useTokens()
	local segmentedControlVariants = useSegmentedControlVariants(
		tokens,
		props.size,
		if Flags.FoundationSegmentedControlBeta then variant else nil,
		if Flags.FoundationSegmentedControlBeta then fillBehavior else nil,
		props.isCircular,
		if Flags.FoundationSegmentedControlBeta then props.isActive else nil
	)

	devAssert(
		props.text == nil or props.icon == nil,
		"Segment: `text` and `icon` are mutually exclusive. Only one can be provided."
	)

	local hasIcon = props.icon ~= nil
	local name
	local iconVariant
	local icon

	if hasIcon then
		if typeof(props.icon) == "table" then
			local propsIcon = props.icon

			name = propsIcon.name
			iconVariant = propsIcon.variant
		else
			name = props.icon
		end
		icon = segmentedControlVariants.icon
	end

	return React.createElement(
		View,
		withCommonProps(props, {
			tag = segmentedControlVariants.segment.tag,
			onActivated = function()
				props.onActivated(props.id)
			end,
			ref = ref,
		}),
		{
			Text = if hasIcon
				then React.createElement(Icon, {
					name = name,
					variant = iconVariant,
					size = icon.size,
					style = icon.style,
					testId = if Flags.FoundationSegmentedControlBeta then `{props.testId}--icon` else nil,
				})
				else React.createElement(Text, {
					tag = segmentedControlVariants.text.tag,
					Text = props.text,
					textStyle =
						if Flags.FoundationSegmentedControlBeta then segmentedControlVariants.text.style else nil,
					testId = if Flags.FoundationSegmentedControlBeta then `{props.testId}--text` else nil,
				}),
		}
	)
end

return React.memo(React.forwardRef(Segment))