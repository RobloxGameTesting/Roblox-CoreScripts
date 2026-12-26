local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local AlertConstants = require(Foundation.Components.AlertActions.AlertConstants)
local AlertSeverity = require(Foundation.Enums.AlertSeverity)
local AlertVariant = require(Foundation.Enums.AlertVariant)
local Breakpoint = require(Foundation.Enums.Breakpoint)
local BreakpointConfig = require(Foundation.Utility.Responsive.BreakpointConfig)
local ButtonGroup = require(Foundation.Components.ButtonGroup)
local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local Flags = require(Foundation.Utility.Flags)
local Icon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local InputSize = require(Foundation.Enums.InputSize)
local Link = require(Foundation.Components.Link)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Text = require(Foundation.Components.Text)
local TextOverflow = require(Foundation.Enums.TextOverflow)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local escapeRichText = require(Foundation.Utility.escapeRichText)
local isBuilderIcon = require(Foundation.Utility.isBuilderIcon)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useAlertVariants = require(script.Parent.useAlertVariants)

local IconVariant = BuilderIcons.IconVariant

local v = {
	variant = AlertVariant.Feedback,
	severity = AlertSeverity.Info,
	testId = "--foundation-alert",
}

local variants = {
	[AlertVariant.Standard] = AlertVariant.Feedback,
	[AlertVariant.Emphasis] = AlertVariant.Feedback,
}

local width = BreakpointConfig.widths[Breakpoint.XSmall]

local function getTrailingLabels(link, actions) -- 1 equivalent call inferred from this helper
	if link then
		return link.text
	end

	return if actions then `{actions.primary.text}|{if actions.secondary then actions.secondary.text else ""}` else ""
end

local function WrappingRichText(props)
	local state, setState = React.useState(0)
	local alertWidth = props.alertWidth
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		if alertWidth <= 0 or x <= alertWidth then
			setState(x)
		end
	end, { alertWidth })

	local children = {
		[`Label-{math.floor(state)}`] = React.createElement(Text, {
			Text = props.text,
			RichText = true,

			tag = {
				["size-full-0"] = true,
				[props.slot.tag] = true,
			},
			padding = props.slot.padding,
			sizeConstraint = if state > 0 then { MaxSize = Vector2.new(state, math.huge) } else nil,
			stateLayer = props.stateLayer,
			onActivated = props.onActivated,
			testId = props.testId,
		}),
	}

	return React.createElement(View, {
		tag = props.slot.tag,
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, children)
end

local function Alert(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local variant = variants[result.variant] or result.variant

	local state, setState = React.useState(Vector2.zero)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
		if result.onAbsoluteSizeChanged then
			result.onAbsoluteSizeChanged(guiObject)
		end
	end, { result.onAbsoluteSizeChanged })

	local state2, setState2 = React.useState(0)
	local callback = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.X)
	end, {})
	local trailingLabels = getTrailingLabels(result.link, result.actions) -- inferred equivalent call

	local ref2 = React.useRef(false)
	React.useEffect(function()
		if ref2.current then
			setState2(0)
		end
		ref2.current = true
	end, { trailingLabels })

	local flag = state.X > 0 and state.X <= width
	local v2 = state.X * 0.3

	local v3 = flag or v2 > 0 and v2 < state2

	local alertVariants = useAlertVariants(tokens, result.severity, variant, v3)

	local buttons = React.useMemo(function()
		if not result.actions then
			return nil
		end

		local list = {
			{
				text = result.actions.primary.text,
				onActivated = result.actions.primary.onActivated,
				variant = ButtonVariant.Standard,
			},
		}
		if result.actions.secondary then
			table.insert(list, {
				text = result.actions.secondary.text,
				onActivated = result.actions.secondary.onActivated,
				variant = ButtonVariant.Utility,
			})
		end

		return list
	end, { result.actions })

	local name = AlertConstants.SEVERITY_TO_ICON[result.severity]
	local variant2 = IconVariant.Filled
	local iconBackplate = alertVariants.iconBackplate
	local icon = result.icon
	if icon ~= nil and result.severity == AlertSeverity.Info then
		local v4 = if typeof(icon) == "string" then icon else icon.name
		if isBuilderIcon(v4) then
			name = v4
			if typeof(icon) == "table" and icon.variant then
				variant2 = icon.variant
			else
				variant2 = IconVariant.Filled
			end

			iconBackplate = nil
		end
	end
	local icon2 = React.createElement(Icon, {
		name = name,
		size = IconSize.Medium,
		variant = variant2,
		style = alertVariants.icon.style,
		LayoutOrder = 2,
		ZIndex = 2,
		testId = `{result.testId}--icon`,
	})
	local icon3 = React.createElement(
		View,
		{ tag = "align-y-center size-0-800 auto-x", LayoutOrder = 1 },
		{
			Content = if iconBackplate
				then React.createElement(View, {
					Size = alertVariants.iconFrame.Size,
					LayoutOrder = 1,
				}, {
					Backplate = React.createElement(View, {
						Size = iconBackplate.Size,
						Position = iconBackplate.Position,
						tag = iconBackplate.tag,
						backgroundStyle = iconBackplate.backgroundStyle,
						LayoutOrder = 1,
						ZIndex = 1,
						testId = `{result.testId}--icon-backplate`,
					}),
					Icon = icon2,
				})
				else icon2,
		}
	)

	local message
	if result.richText then
		message = React.createElement(WrappingRichText, {
			slot = alertVariants.message,
			text = result.text,
			LayoutOrder = 2,
			testId = `{result.testId}--message`,
			alertWidth = state.X,
		})
	else
		message = React.createElement(Text, {
			Text = result.text,
			tag = alertVariants.message.tag,
			padding = alertVariants.message.padding,
			LayoutOrder = 2,
			testId = `{result.testId}--message`,
		})
	end

	local onAbsoluteSizeChanged2 = if not v3 then callback else nil
	local trailing
	if result.link and Flags.FoundationAlertUseLink then
		trailing = React.createElement(View, {
			tag = alertVariants.linkContainer.tag,
			padding = alertVariants.link.padding,
			LayoutOrder = 3,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
		}, {
			Link = React.createElement(Link, {
				text = result.link.text,
				onActivated = result.link.onActivated,
				hasUnderline = true,
				textOverflow = if v3 then TextOverflow.Wrap else TextOverflow.None,
				testId = `{result.testId}--link`,
			}),
		})
	elseif result.link then
		trailing = if v3
			then React.createElement(WrappingRichText, {
				slot = alertVariants.link,
				text = `<u>{escapeRichText(result.link.text)}</u>`,
				LayoutOrder = 3,
				testId = `{result.testId}--link`,
				alertWidth = state.X,
				onActivated = result.link.onActivated,
				stateLayer = { affordance = StateLayerAffordance.None },
			})
			else React.createElement(Text, {
				Text = `<u>{escapeRichText(result.link.text)}</u>`,
				RichText = true,
				tag = alertVariants.link.tag,
				padding = alertVariants.link.padding,
				stateLayer = { affordance = StateLayerAffordance.None },
				onActivated = result.link.onActivated,
				LayoutOrder = 3,
				testId = `{result.testId}--link`,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
			})
	elseif buttons then
		trailing = React.createElement(ButtonGroup, {
			buttons = buttons,
			size = InputSize.Small,
			LayoutOrder = 3,
			testId = `{result.testId}--actions`,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
		})
	end

	local close
	if result.onClose then
		close = if Flags.FoundationDeprecateCloseAffordance
			then React.createElement(ActionAffordance, {
				onActivated = result.onClose,
				action = ActionAffordanceAction.Dismiss,
				size = InputSize.Small,
				variant = ActionAffordanceVariant.Utility,
				LayoutOrder = 4,
				testId = `{result.testId}--close`,
			})
			else React.createElement(CloseAffordance, {
				onActivated = result.onClose,
				size = InputSize.Small,
				variant = CloseAffordanceVariant.Utility,
				LayoutOrder = 4,
				testId = `{result.testId}--close`,
			})
	end

	local children
	if v3 then
		children = {
			Icon = icon3,
			Stack = React.createElement(View, {
				LayoutOrder = 2,
				tag = alertVariants.stack.tag,
				testId = `{result.testId}--stack`,
			}, {
				Message = message,
				Trailing = trailing,
			}),
			Close = close,
		}
	else
		children = {
			Icon = icon3,
			Message = message,
			Trailing = trailing,
			Close = close,
		}
	end

	local props = withCommonProps(result, {
		tag = alertVariants.container.tag,
		backgroundStyle = alertVariants.container.backgroundStyle,
		ref = ref,
	})
	props.onAbsoluteSizeChanged = onAbsoluteSizeChanged

	local children2
	if variant == AlertVariant.System then
		children2 = {
			TopBorder = React.createElement(View, {
				Size = alertVariants.border.Size,
				backgroundStyle = alertVariants.border.backgroundStyle,
				LayoutOrder = 1,
				testId = `{result.testId}--top-border`,
			}),
			Main = React.createElement(View, {
				tag = alertVariants.main.tag,
				LayoutOrder = 2,
			}, children),
			BottomBorder = React.createElement(View, {
				Size = alertVariants.border.Size,
				backgroundStyle = alertVariants.border.backgroundStyle,
				LayoutOrder = 3,
				testId = `{result.testId}--bottom-border`,
			}),
		}
	else
		children2 = children
	end

	return React.createElement(View, props, children2)
end

return React.memo(React.forwardRef(Alert))