local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local ActionAffordance = require(Foundation.Components.ActionAffordance)
local ActionAffordanceAction = require(Foundation.Enums.ActionAffordanceAction)
local ActionAffordanceVariant = require(Foundation.Enums.ActionAffordanceVariant)
local AlertActions = require(Foundation.Components.AlertActions)
local AlertConstants = require(Foundation.Components.AlertActions.AlertConstants)
local AlertSeverity = require(Foundation.Enums.AlertSeverity)
local AlertVariant = require(Foundation.Enums.AlertVariant)
local Breakpoint = require(Foundation.Enums.Breakpoint)
local BuilderIcons = require(parent.BuilderIcons)
local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local Flags = require(Foundation.Utility.Flags)
local Icon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local IconVariant = BuilderIcons.IconVariant
local InputSize = require(Foundation.Enums.InputSize)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useBreakpoint = require(Foundation.Providers.Responsive.Hooks.useBreakpoint)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useSystemBannerVariants = require(script.Parent.useSystemBannerVariants)

local SEVERITY_TO_ICON = AlertConstants.SEVERITY_TO_ICON

local v = {
	variant = AlertVariant.Standard,
	testId = "--foundation-system-banner",
}

local standards = {
	[AlertVariant.System] = AlertVariant.Standard,
	[AlertVariant.Feedback] = AlertVariant.Standard,
}

local function SystemBanner(p, p2)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local systemBannerVariants = useSystemBannerVariants(
		tokens,
		standards[result.variant] or result.variant,
		result.severity
	)

	local state, setState = React.useState(nil)
	local ref = ReactUtils.useComposedRef(p2, setState)

	local breakpoint = useBreakpoint(state)
	local isXSmall = breakpoint == Breakpoint.XSmall

	local element = React.useMemo(function()
		return (React.createElement(AlertActions, {
			actions = result.actions,
			testId = `{result.testId}--actions`,
			LayoutOrder = 3,
			tag = {
				["row gap-small auto-xy"] = true,
				["align-x-left"] = isXSmall,
				["align-x-right"] = not isXSmall,
			},
			padding = if isXSmall then { top = UDim.new(0, tokens.Gap.Small) } else nil,
		}))
	end, { result.actions, result.testId, isXSmall, tokens.Gap.Small })

	local value = React.useMemo(function()
		return { colorNamespace = systemBannerVariants.container.colorNamespace }
	end, { systemBannerVariants.container.colorNamespace })

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = {
				[systemBannerVariants.container.tag] = true,
				["align-y-center"] = result.title == "" or result.description == nil,
				["align-y-top"] = result.title ~= "" and result.description ~= nil,
			},
			ref = ref,
		}),
		React.createElement(PresentationContext.Provider, { value = value }, {
			Icon = React.createElement(Icon, {
				LayoutOrder = 1,
				name = SEVERITY_TO_ICON[result.severity],
				size = IconSize.Large,
				variant = IconVariant.Filled,
				style = systemBannerVariants.icon.style,
				testId = `{result.testId}--icon`,
			}),
			Content = React.createElement(View, {
				LayoutOrder = 2,
				tag = {
					["fill auto-xy"] = true,
					col = isXSmall,
					row = not isXSmall,
				},
				testId = `{result.testId}--content`,
			}, {
				Text = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "col auto-xy" },
					{
						Title = if result.title ~= ""
							then React.createElement(Text, {
								Text = result.title,
								textStyle = systemBannerVariants.title.style,
								tag = systemBannerVariants.title.tag,
								LayoutOrder = 1,
								testId = `{result.testId}--title`,
							})
							else nil,

						Description = if result.description
							then React.createElement(Text, {
								Text = result.description,
								textStyle = systemBannerVariants.description.style,
								tag = systemBannerVariants.description.tag,
								LayoutOrder = 2,
								testId = `{result.testId}--description`,
							})
							else nil,

						Actions = if isXSmall then element else nil,
					}
				),
			}),
			Actions = if not isXSmall then element else nil,
			Close = if result.onClose ~= nil
				then (if Flags.FoundationDeprecateCloseAffordance then React.createElement(ActionAffordance, {
					onActivated = result.onClose,
					action = ActionAffordanceAction.Dismiss,
					size = InputSize.Small,
					variant = ActionAffordanceVariant.Utility,
					LayoutOrder = 4,
					testId = `{result.testId}--close`,
				}) else React.createElement(CloseAffordance, {
					onActivated = result.onClose,
					size = InputSize.Small,
					variant = CloseAffordanceVariant.Utility,
					LayoutOrder = 4,
					testId = `{result.testId}--close`,
				}))
				else nil,
		})
	)
end

return React.memo(React.forwardRef(SystemBanner))