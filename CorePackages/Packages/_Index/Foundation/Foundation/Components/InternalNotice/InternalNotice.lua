local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local Flags = require(Foundation.Utility.Flags)
local Icon = require(Foundation.Components.Icon)
local InputSize = require(Foundation.Enums.InputSize)
local Link = require(Foundation.Components.Link)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Text = require(Foundation.Components.Text)
local TextOverflow = require(Foundation.Enums.TextOverflow)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local escapeRichText = require(Foundation.Utility.escapeRichText)
local useInternalNoticeLayout = require(script.Parent.useInternalNoticeLayout)
local useInternalNoticeVariantsProps = require(script.Parent.useInternalNoticeVariantsProps)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local function InternalNotice(props, ref)
	local testId = props.testId or "--foundation-internal-notice"
	local tokens = useTokens()

	local size_600 = tokens.Size.Size_600
	local udim = UDim2.fromOffset(0, size_600)
	local sizeConstraint = React.useMemo(function()
		return { MinSize = Vector2.new(0, size_600) }
	end, { size_600 })

	local internalNoticeLayout = useInternalNoticeLayout(props.onAbsoluteSizeChanged)
	local isStacked = internalNoticeLayout.isStacked
	local internalNoticeVariantsProps = useInternalNoticeVariantsProps(
		props.variantProps,
		isStacked,
		props.truncation == true
	)

	local icon = if typeof(props.icon) == "string" then { name = props.icon, variant = nil } else props.icon

	local icon2
	if icon then
		icon2 = React.createElement(Icon, {
			name = icon.name,
			variant = icon.variant,
			size = internalNoticeVariantsProps.icon.size,
			style = internalNoticeVariantsProps.icon.style,
			LayoutOrder = 1,
			testId = `{testId}--icon`,
		})
	end

	local icon3
	if icon2 then
		icon3 = React.createElement(View, {
			tag = "col align-y-center auto-x",
			Size = udim,
			LayoutOrder = 1,
		}, { Icon = icon2 })
	end

	local message = React.createElement(Text, {
		Text = props.text,
		tag = internalNoticeVariantsProps.message.tag,
		padding = internalNoticeVariantsProps.message.padding,
		LayoutOrder = 2,
		testId = `{testId}--message`,
	})

	local linkContainer = internalNoticeVariantsProps.linkContainer
	local link
	if props.link and Flags.FoundationInternalNoticeUseLink then
		link = React.createElement(View, {
			tag = if linkContainer then linkContainer.tag else nil,
			padding = internalNoticeVariantsProps.link.padding,
			LayoutOrder = if isStacked then 3 else 2,
			onAbsoluteSizeChanged = internalNoticeLayout.measureInlineLink,
		}, {
			Link = React.createElement(Link, {
				text = props.link.text,
				onActivated = props.link.onActivated,
				size = internalNoticeVariantsProps.link.size,
				hasUnderline = true,
				textOverflow = if not isStacked then TextOverflow.None
					elseif props.truncation then TextOverflow.Truncate
					else TextOverflow.Wrap,
				testId = `{testId}--link`,
			}),
		})
	elseif props.link then
		link = React.createElement(Text, {
			Text = `<u>{escapeRichText(props.link.text)}</u>`,
			RichText = true,
			tag = internalNoticeVariantsProps.link.tag,
			padding = internalNoticeVariantsProps.link.padding,
			sizeConstraint = internalNoticeLayout.stackedLinkConstraint,
			stateLayer = { affordance = StateLayerAffordance.None },
			onActivated = props.link.onActivated,
			LayoutOrder = if isStacked then 3 else 2,
			testId = `{testId}--link`,
			onAbsoluteSizeChanged = internalNoticeLayout.measureInlineLink,
		})
	end

	local close
	if props.onClose then
		close = React.createElement(View, {
			tag = "col align-y-center auto-x",
			Size = udim,
			LayoutOrder = 3,
		}, {
			Close = if Flags.FoundationDeprecateCloseAffordance
				then React.createElement(ActionAffordance, {
					onActivated = props.onClose,
					action = ActionAffordanceAction.Dismiss,
					size = InputSize.Small,
					variant = ActionAffordanceVariant.UtilityCompact,
					LayoutOrder = 1,
					testId = `{testId}--close`,
				})
				else React.createElement(CloseAffordance, {
					onActivated = props.onClose,
					size = InputSize.Small,
					variant = CloseAffordanceVariant.Utility,
					hasPadding = false,
					LayoutOrder = 1,

					testId = `{testId}--close`,
				}),
		})
	end

	local container = internalNoticeVariantsProps.container
	local props2 = withCommonProps(props, {
		tag = if container then container.tag else nil,
		backgroundStyle = if container then container.backgroundStyle else nil,
		ref = ref,
	})
	props2.onAbsoluteSizeChanged = internalNoticeLayout.onNoticeAbsoluteSizeChanged

	local main = React.createElement(
		View,
		{
			tag = internalNoticeVariantsProps.content.tag,
			padding = internalNoticeVariantsProps.content.padding,
			LayoutOrder = if internalNoticeVariantsProps.border then 2 else 1,
		},
		if isStacked then {
			Icon = icon3,
			Stack = React.createElement(View, {
				LayoutOrder = 2,
				tag = internalNoticeVariantsProps.stack.tag,
				sizeConstraint = sizeConstraint,
				onAbsoluteSizeChanged = internalNoticeLayout.onStackedColumnAbsoluteSizeChanged,
				testId = `{testId}--stack`,
			}, {
				Message = message,
				Link = link,
			}),
			Close = close,
		} else {
			Leading = React.createElement(View, {
				tag = internalNoticeVariantsProps.leading.tag,
				sizeConstraint = sizeConstraint,
				LayoutOrder = 1,
				testId = `{testId}--leading`,
			}, {
				Icon = icon3,
				Message = message,
			}),
			Link = link,
			Close = close,
		}
	)

	return React.createElement(
		View,
		props2,
		if internalNoticeVariantsProps.border then {
			TopBorder = React.createElement(View, {
				Size = internalNoticeVariantsProps.border.Size,
				backgroundStyle = internalNoticeVariantsProps.border.backgroundStyle,
				LayoutOrder = 1,
				testId = `{testId}--top-border`,
			}),
			Main = main,
			BottomBorder = React.createElement(View, {
				Size = internalNoticeVariantsProps.border.Size,
				backgroundStyle = internalNoticeVariantsProps.border.backgroundStyle,
				LayoutOrder = 3,
				testId = `{testId}--bottom-border`,
			}),
		} else { Main = main }
	)
end

return React.memo(React.forwardRef(InternalNotice))