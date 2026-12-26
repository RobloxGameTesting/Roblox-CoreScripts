local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local InputSize = require(Foundation.Enums.InputSize)

local Flags = require(Foundation.Utility.Flags)
local IconButton = require(Foundation.Components.IconButton)
local View = require(Foundation.Components.View)
local useCardVariants = require(script.Parent.Parent.useCardVariants)

local Icon = BuilderIcons.Icon
local Small = InputSize.Small

local function CardActions(props)
	local variantProps = props.variantProps
	local variant
	if props.isOverMedia then
		variant = ActionAffordanceVariant.OverMedia
	else
		variant = ActionAffordanceVariant.Utility
	end

	return React.createElement(View, {
		tag = variantProps.actions.tag,
		AnchorPoint = if props.isInline then nil else Vector2.new(1, 0),
		Position = if props.isInline then nil else UDim2.fromScale(1, 0),
		LayoutOrder = if props.isInline then 2 else nil,
		ZIndex = 2,
		testId = `{props.testId}--actions`,
	}, {
		Overflow = if props.onOverflow
			then (if Flags.FoundationCardActionAffordance then React.createElement(ActionAffordance, {
				onActivated = props.onOverflow,
				action = ActionAffordanceAction.Overflow,
				variant = variant,
				size = Small,
				isCircular = true,
				ref = props.overflowRef,
				LayoutOrder = 1,
				testId = `{props.testId}--overflow`,
			}) else React.createElement(IconButton, {
				onActivated = props.onOverflow,
				icon = Icon.ThreeDotsHorizontal,
				variant = if props.isOverMedia then ButtonVariant.OverMedia else ButtonVariant.Utility,
				size = Small,
				isCircular = true,
				ref = props.overflowRef,
				LayoutOrder = 1,
				testId = `{props.testId}--overflow`,
			}))
			else nil,

		Close = if props.onClose
			then (if Flags.FoundationCardActionAffordance then React.createElement(ActionAffordance, {
				onActivated = props.onClose,
				action = ActionAffordanceAction.Dismiss,
				variant = variant,
				size = Small,
				isCircular = true,
				LayoutOrder = 2,
				testId = `{props.testId}--close`,
			}) else React.createElement(IconButton, {
				onActivated = props.onClose,
				icon = Icon.X,
				variant = if props.isOverMedia then ButtonVariant.OverMedia else ButtonVariant.Utility,
				size = Small,
				isCircular = true,
				LayoutOrder = 2,
				testId = `{props.testId}--close`,
			}))
			else nil,
	})
end

return CardActions