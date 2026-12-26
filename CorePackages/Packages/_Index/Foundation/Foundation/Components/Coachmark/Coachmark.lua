local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Constants = require(Foundation.Constants)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local Button = require(Foundation.Components.Button)
local ButtonGroup = require(Foundation.Components.ButtonGroup)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local FillBehavior = require(Foundation.Enums.FillBehavior)
local Flags = require(Foundation.Utility.Flags)
local InputSize = require(Foundation.Enums.InputSize)
local Logger = require(Foundation.Utility.Logger)
local Orientation = require(Foundation.Enums.Orientation)
local Popover = require(Foundation.Components.Popover)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local Radius = require(Foundation.Enums.Radius)
local Text = require(Foundation.Components.Text)
local Translator = require(Foundation.Utility.Localization.Translator)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	isOpen = false,
	align = PopoverAlign.Start,
	side = PopoverSide.Right,
	hasArrow = true,
	actionsFillBehavior = if Flags.FoundationEducationalTooltipRefresh then FillBehavior.Fill else nil,
	testId = "--foundation-coachmark",
}

local value = { colorNamespace = ColorNamespace.Inverse }

local function stepsText(current: number, total: number) -- 1 equivalent call inferred from this helper
	return Translator:FormatByKey("CommonUI.Controls.Label.PageCount", { current = current, total = total })
end

local function Coachmark(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local scaledValue = useScaledValue(
		if Flags.FoundationEducationalTooltipRefresh then Constants.TOOLTIP_MAX_WIDTH else 320
	)
	local scaledValue2 = useScaledValue(240)
	local x = if result.media then scaledValue2 else tokens.Size.Size_3000

	local children = React.useMemo(function()
		local children = {}

		if not result.actions then
			return children
		end

		for layoutOrder, action in result.actions do
			if not Flags.FoundationEducationalTooltipRefresh and layoutOrder > 2 then
				Logger:warning(`Coachmark only supports up to {2} actions`)
				break
			end

			if Flags.FoundationEducationalTooltipRefresh then
				children[layoutOrder] = action
			else
				local v = {
					LayoutOrder = layoutOrder,
					size = InputSize.Medium,
					fillBehavior = FillBehavior.Fill,
					testId = `{result.testId}--action-{layoutOrder}`,
				}
				local props = Dash.union(action, v)
				children["CoachmarkButton" .. layoutOrder] = React.createElement(Button, props)
			end
		end
		return children
	end, { result.actions, result.testId })

	local v2 = result.onClose and not result.media
	local v3
	if Flags.FoundationEducationalTooltipBodyOnlyContentLayout then
		v3 = result.title == ""
			and result.text ~= nil
			and result.text ~= ""
			and result.media == nil
			and result.steps == nil
			and (result.actions == nil or #result.actions == 0)
	else
		v3 = false
	end

	local createElement = React.createElement
	local root = Popover.Root
	local props = {
		isOpen = result.isOpen,
		testId = result.testId,
	}
	local anchor = React.createElement(
		Popover.Anchor,
		withCommonProps(result, { anchorRef = result.anchorRef }),
		result.children
	)
	local reactCreateElement = React.createElement
	local content = Popover.Content
	local props2 = {
		hasArrow = result.hasArrow,
		align = result.align,
		DO_NOT_USE_hasContentInputSink = true,
		onPressedOutside = result.onPressedOutside,
		side = {
			position = result.side,
			offset = tokens.Size.Size_200,
		},
		radius = Radius.Medium,
		backgroundStyle = tokens.Inverse.Surface.Surface_0,
		selection = result.selection,
		selectionGroup = result.selectionGroup,
		ref = ref,
	}
	local createElement2 = React.createElement
	local provider = PresentationContext.Provider
	local props3 = { value = value }
	local createElement3 = React.createElement
	local props4 = {
		testId = result.testId,
		tag = Flags.FoundationEducationalTooltipRefresh and "col auto-xy"
			or "col gap-medium auto-xy padding-bottom-medium",

		sizeConstraint = {
			MaxSize = Vector2.new(scaledValue, math.huge),
			MinSize = if Flags.FoundationEducationalTooltipRefresh then Vector2.new(x, 0) else nil,
		},
	}

	local closeAffordanceContainer
	if result.onClose then
		closeAffordanceContainer = React.createElement("Folder", {}, {
			CloseAffordance = if Flags.FoundationDeprecateCloseAffordance
				then React.createElement(ActionAffordance, {
					onActivated = result.onClose,
					action = ActionAffordanceAction.Dismiss,
					size = InputSize.Small,
					variant = ActionAffordanceVariant.Utility,
					Position = UDim2.new(1, -tokens.Padding.Small, 0, tokens.Padding.Small),
					AnchorPoint = Vector2.new(1, 0),
					ZIndex = 2,
					testId = `{result.testId}--close-affordance`,
				})
				else React.createElement(CloseAffordance, {
					onActivated = result.onClose,
					size = InputSize.Small,
					variant = CloseAffordanceVariant.Utility,
					Position = UDim2.new(1, -tokens.Padding.Small, 0, tokens.Padding.Small),
					AnchorPoint = Vector2.new(1, 0),
					ZIndex = 2,
					testId = `{result.testId}--close-affordance`,
				}),
		})
	end

	local media
	if result.media then
		media = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "size-full-0 auto-y" },
			result.media
		)
	end

	local createElement4 = React.createElement

	local tag = {
		[Flags.FoundationEducationalTooltipRefresh and "col auto-xy" or "col gap-xsmall auto-xy"] = not Flags.FoundationEducationalTooltipBodyOnlyContentLayout
			or not v3,

		["col align-y-center auto-xy"] = if Flags.FoundationEducationalTooltipBodyOnlyContentLayout then v3 else false,

		[Flags.FoundationEducationalTooltipRefresh and "padding-medium" or "padding-x-medium padding-bottom-xsmall padding-top-medium"] = not v2
			and not v3,
	}
	local padding

	if v3 then
		padding = {
			top = UDim.new(0, tokens.Padding.Small),
			bottom = UDim.new(0, tokens.Padding.Small),
			left = UDim.new(0, tokens.Padding.Medium),
			right = UDim.new(
				0,
				if v2 then tokens.Size.Size_1200 else tokens.Padding.Medium
			),
		}
	elseif v2 then
		padding = {
			top = UDim.new(0, tokens.Padding.Medium),
			bottom = UDim.new(
				0,
				if Flags.FoundationEducationalTooltipRefresh then tokens.Padding.Medium else tokens.Padding.XSmall
			),
			left = UDim.new(0, tokens.Padding.Medium),
			right = UDim.new(0, tokens.Size.Size_1200),
		}
	else
		padding = nil
	end

	local props5 = {
		LayoutOrder = 2,
		tag = tag,
		padding = padding,
		sizeConstraint = if v3 then { MinSize = Vector2.new(0, tokens.Size.Size_800) } else nil,
	}
	local children2 = {
		CloseAffordanceContainer = closeAffordanceContainer,
		Media = media,
		ContentSection = createElement4(View, props5, {
			StepIndicator = if result.steps
				then React.createElement(Text, {
					LayoutOrder = 1,
					Text = stepsText(result.steps.current, result.steps.total), -- inferred equivalent call
					tag = Flags.FoundationEducationalTooltipRefresh
						and "auto-xy text-caption-medium text-align-x-left text-truncate-end content-inverse-default"
						or "auto-xy text-label-small text-align-x-left text-truncate-end content-inverse-default",

					testId = `{result.testId}--step-indicator`,
				})
				else nil,

			Header = if result.title ~= ""
				then React.createElement(Text, {
					LayoutOrder = 2,
					Text = result.title,
					tag = "auto-xy text-title-large text-align-x-left text-truncate-split content-inverse-emphasis",
					testId = `{result.testId}--header`,
				})
				else nil,

			Text = if result.text and result.text ~= ""
				then React.createElement(Text, {
					LayoutOrder = 3,
					Text = result.text,
					tag = "auto-xy text-body-medium text-wrap text-align-x-left content-inverse-default",
					padding = if Flags.FoundationEducationalTooltipRefresh
						then (if result.title ~= "" then { top = UDim.new(0, tokens.Size.Size_100) } else nil)
						else nil,

					testId = `{result.testId}--text`,
				})
				else nil,
		}),

		Actions = if result.actions and #result.actions > 0
			then React.createElement(
				View,
				{
					LayoutOrder = 3,
					tag = Flags.FoundationEducationalTooltipRefresh
						and "row align-x-right size-full-0 auto-y padding-x-medium padding-bottom-medium"
						or "row gap-small size-full-0 auto-y padding-x-medium",
				},
				if Flags.FoundationEducationalTooltipRefresh then {
					ButtonGroup = React.createElement(ButtonGroup, {
						buttons = children,
						fillBehavior = result.actionsFillBehavior,
						maxButtonCount = 2,
						orientation = Orientation.Horizontal,
						size = InputSize.Small,
						testId = `{result.testId}--actions`,
					}),
				} else children
			)
			else nil,
	}
	local children3 = {
		Anchor = anchor,
		Content = reactCreateElement(
			content,
			props2,
			createElement2(
				provider,
				props3,
				createElement3(View, props4, children2)
			)
		),
	}
	return createElement(root, props, children3)
end

return React.memo(React.forwardRef(Coachmark))