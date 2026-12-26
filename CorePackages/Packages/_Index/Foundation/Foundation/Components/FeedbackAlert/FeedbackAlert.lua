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
local BuilderIcons = require(parent.BuilderIcons)
local CloseAffordance = require(Foundation.Components.CloseAffordance)
local CloseAffordanceVariant = require(Foundation.Enums.CloseAffordanceVariant)
local ControlState = require(Foundation.Enums.ControlState)
local Flags = require(Foundation.Utility.Flags)
local Icon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local InputSize = require(Foundation.Enums.InputSize)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local escapeRichText = require(Foundation.Utility.escapeRichText)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)
local IconVariant = BuilderIcons.IconVariant

local useFeedbackAlertVariants = require(script.Parent.useFeedbackAlertVariants)

local v = { testId = "--foundation-feedback-alert" }

local function FeedbackAlert(p, p2)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local feedbackAlertVariants = useFeedbackAlertVariants(tokens, result.severity)

	local ref = ReactUtils.useComposedRef(p2)

	local escapedRichText = if result.link then escapeRichText(result.link.text) else nil
	local state, setState = React.useState(false)
	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = feedbackAlertVariants.container.tag,
			stroke = feedbackAlertVariants.stroke,
			backgroundStyle = feedbackAlertVariants.backgroundStyle,
			ref = ref,
		}),
		{
			HeaderRow = React.createElement(View, {
				LayoutOrder = 1,
				tag = feedbackAlertVariants.headerRow.tag,
				testId = `{result.testId}--header`,
			}, {
				Icon = React.createElement(Icon, {
					LayoutOrder = 1,
					name = AlertConstants.SEVERITY_TO_ICON[result.severity],
					size = IconSize.Large,
					variant = IconVariant.Filled,
					style = feedbackAlertVariants.icon.style,
					testId = `{result.testId}--icon`,
				}),
				Content = React.createElement(View, {
					LayoutOrder = 2,
					tag = "row align-y-center fill gap-xsmall auto-y",
					testId = `{result.testId}--content`,
				}, {
					Title = React.createElement(Text, {
						Text = result.title,
						tag = feedbackAlertVariants.title.tag,
						LayoutOrder = 1,
						testId = `{result.testId}--title`,
					}),
					Subtitle = if result.subtitle
						then React.createElement(Text, {
							Text = result.subtitle,
							tag = feedbackAlertVariants.subtitle.tag,
							LayoutOrder = 2,
							testId = `{result.testId}--subtitle`,
						})
						else nil,

					Separator = if result.link
						then React.createElement(Text, {
							Text = "·",
							tag = "auto-xy text-body-medium content-default",
							LayoutOrder = 3,
							testId = `{result.testId}--separator`,
						})
						else nil,

					Link = if result.link
						then React.createElement(Text, {
							Text = if state then `<u>{escapedRichText}</u>` else escapedRichText,
							RichText = true,
							tag = feedbackAlertVariants.link.tag,
							LayoutOrder = 4,
							stateLayer = { affordance = StateLayerAffordance.None },
							onStateChanged = onStateChanged,
							onActivated = result.link.onActivated,
							testId = `{result.testId}--link`,
						})
						else nil,
				}),

				Close = if result.onClose ~= nil
					then (if Flags.FoundationDeprecateCloseAffordance then React.createElement(ActionAffordance, {
						onActivated = result.onClose,
						action = ActionAffordanceAction.Dismiss,
						size = InputSize.XSmall,
						variant = ActionAffordanceVariant.Utility,
						LayoutOrder = 3,
						testId = `{result.testId}--close`,
					}) else React.createElement(CloseAffordance, {
						onActivated = result.onClose,
						size = InputSize.XSmall,
						variant = CloseAffordanceVariant.Utility,
						LayoutOrder = 3,
						testId = `{result.testId}--close`,
					}))
					else nil,
			}),

			Description = if result.description
				then React.createElement(Text, {
					Text = result.description,
					tag = feedbackAlertVariants.description.tag,
					LayoutOrder = 2,
					testId = `{result.testId}--description`,
				})
				else nil,

			Actions = React.createElement(AlertActions, {
				actions = result.actions,
				testId = `{result.testId}--actions`,
				LayoutOrder = 3,
			}),
		}
	)
end

return React.memo(React.forwardRef(FeedbackAlert))