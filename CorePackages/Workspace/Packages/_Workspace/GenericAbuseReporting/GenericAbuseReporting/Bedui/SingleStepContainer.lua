local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local SingleStepInnerContentRenderer = require(GenericAbuseReporting.Bedui.SingleStepInnerContentRenderer)

local function SingleStepContainer(props)
	local tokens = useTokens()

	local contentConfig = props.contentConfig or props.node.innerContentConfig

	return React.createElement(
		View,
		{ tag = "size-full-0 auto-y col gap-medium" },
		{
			Title = React.createElement(Text, {
				Text = props.node.title,
				fontStyle = tokens.Typography.HeadingLarge,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				tag = "auto-xy padding-bottom-medium",
				LayoutOrder = 0,
			}),
			Subtitle = if props.node.subtitle and #props.node.subtitle > 0
				then React.createElement(Text, {
					Text = props.node.subtitle,
					fontStyle = tokens.Typography.LabelLarge,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					tag = "auto-xy padding-bottom-medium",
					LayoutOrder = 1,
				})
				else nil,

			InnerContent = React.createElement(
				View,
				{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
				{
					InnerContentRenderer = React.createElement(SingleStepInnerContentRenderer, {
						contentConfig = contentConfig,
						formDataKeysWithError = props.formDataKeysWithError,
					}),
				}
			),
		}
	)
end

return React.memo(SingleStepContainer)