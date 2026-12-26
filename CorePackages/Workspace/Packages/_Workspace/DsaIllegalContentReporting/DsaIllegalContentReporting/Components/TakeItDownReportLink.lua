local DsaIllegalContentReporting = script:FindFirstAncestor("DsaIllegalContentReporting")
local parent = DsaIllegalContentReporting.Parent

local Foundation = require(parent.Foundation)
local default = require(parent.LinkingProtocol).LinkingProtocol.default
local Localization = require(parent.Localization)
local React = require(parent.React)

local ControlState = Foundation.Enums.ControlState
local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text
local useLocalization = Localization.Hooks.useLocalization
local View = Foundation.View

local defineFastString = game:DefineFastString(
	"TakeItDownReportLink",
	"https://www.roblox.com/non-consensual-intimate-imagery-removal-request"
)

local function TakeItDownReportLink(props)
	local state, setState = React.useState(false)

	local localization = useLocalization({ TakeItDownReportLinkText = "Feature.ReportAbuse.Label.TakeItDownCopy" })

	local text = `<b>{localization.TakeItDownReportLinkText}</b> {getIconRichText(IconName.ArrowUpRightFromSquare)}`

	local onActivated = React.useCallback(function()
		default:openURL(defineFastString)
	end, {})

	local onStateChanged = React.useCallback(function(p)
		setState(p == ControlState.Hover)
	end, {})

	return React.createElement(
		View,
		{
			tag = "auto-xy",
			LayoutOrder = props.layoutOrder,
		},
		React.createElement(Text, {
			Text = if state then `<u>{text}</u>` else text,
			RichText = true,
			onActivated = onActivated,
			onStateChanged = onStateChanged,
			tag = "auto-xy radius-small padding-xsmall text-wrap text-body-small",
		})
	)
end

return React.memo(TakeItDownReportLink)