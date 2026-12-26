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

local defineFastString = game:DefineFastString("GenericReportLink", "https://www.roblox.com/illegal-content-reporting")
local defineFastFlag = game:DefineFastFlag("ImproveIllegalContentReportingLinkLook", false)

function GenericReportLink()
	local state, setState
	if defineFastFlag then
		state, setState = React.useState(false)
	end

	local localization = useLocalization({
		GenericReportLinkText = "Feature.ReportAbuse.Label.GenericReportIllegalContentMessage",
	})

	local text
	if defineFastFlag then
		text = `<b>{localization.GenericReportLinkText}</b> {getIconRichText(IconName.ArrowUpRightFromSquare)}`
	end

	local onActivated = React.useCallback(function()
		default:openURL(defineFastString)
	end, {})

	local callback
	if defineFastFlag then
		callback = React.useCallback(function(p)
			setState(p == ControlState.Hover)
		end, {})
	end

	return React.createElement(
		View,
		{ tag = "auto-xy col gap-small" },
		{
			React.createElement(Text, {
				Text = if defineFastFlag
					then (if state then `<u>{text}</u>` else text)
					else `<b>{localization.GenericReportLinkText}</b>`,
				RichText = true,
				onActivated = onActivated,
				onStateChanged = if defineFastFlag then callback else nil,
				tag = "auto-xy radius-small padding-xsmall text-wrap text-body-small",
			}),
		}
	)
end

return React.memo(GenericReportLink)