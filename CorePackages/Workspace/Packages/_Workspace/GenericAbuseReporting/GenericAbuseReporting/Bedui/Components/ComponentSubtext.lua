local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function ComponentSubtext(props)
	local tokens = useTokens()

	return React.createElement(Text, {
		Text = props.requirementMessage,

		textStyle = if props.isOptional then tokens.Color.Content.Muted else tokens.Color.System.Alert,
		fontStyle = tokens.Typography.CaptionMedium,
		tag = "auto-xy",

		Visible = not (not props.isOptional and not props.isErrorState),
		LayoutOrder = props.layoutOrder,
	})
end

return React.memo(ComponentSubtext)