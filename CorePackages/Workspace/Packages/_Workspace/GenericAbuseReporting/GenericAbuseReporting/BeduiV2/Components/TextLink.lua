local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ControlState = Foundation.Enums.ControlState
local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text

local function TextLink(props)
	local state, setState = React.useState(false)
	local iconRichText = getIconRichText(IconName.ArrowUpRightFromSquare)

	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	return React.createElement(Text, {
		Text = if state then `<u>{props.text}</u> {iconRichText}` else `{props.text} {iconRichText}`,
		RichText = true,
		onActivated = props.onActivated,
		onStateChanged = onStateChanged,
		tag = props.tag or "auto-xy text-body-medium text-wrap text-align-x-left radius-small content-emphasis",
		LayoutOrder = props.layoutOrder,
	})
end

return React.memo(TextLink)