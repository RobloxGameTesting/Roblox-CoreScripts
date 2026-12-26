local DsaIllegalContentReporting = script:FindFirstAncestor("DsaIllegalContentReporting")
local parent = DsaIllegalContentReporting.Parent
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Localization = require(parent.Localization)
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput

local ControlState = Foundation.Enums.ControlState
local Text = Foundation.Text
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local _ = { OPEN_CUSTOM_WEBVIEW = 20 }

local function OSAReportLink()
	local tokens = useTokens()
	local backgroundStyle, setBackgroundStyle = React.useState(nil)
	local isDirectional = usePreferredInput() == Responsive.Input.Directional
	local isSpatial = Responsive.useIsSpatial()
	local v = isDirectional or isSpatial

	local localization = useLocalization({
		HelpPageTitle = "Feature.ReportAbuse.DSAIllegal.ReportPageTitle",
		OSACopy1 = "Feature.ReportAbuse.Message.OSACopy1",
		OSACopy2 = "Feature.ReportAbuse.Message.OSACopy2",
		OSACopy3 = "Feature.ReportAbuse.Message.OSACopy3",
		OSACopy4 = "Feature.ReportAbuse.Message.OSACopy4",
		OSACopyReadOnly = "Feature.ReportAbuse.Message.OSACopyReadOnly",
	})

	local callback = React.useCallback(function()
		local json = HttpService:JSONEncode({
			title = localization.HelpPageTitle,
			presentationStyle = nil,
			visible = true,
			url = "https://www.roblox.com/illegal-content-reporting",
		})
		GuiService:BroadcastNotification(json, 20)
	end, {})

	local callback2 = React.useCallback(function(p)
		if p == ControlState.Hover then
			setBackgroundStyle(tokens.Color.State.Hover)
		elseif p == ControlState.Pressed then
			setBackgroundStyle(tokens.Color.State.Press)
		else
			setBackgroundStyle(nil)
		end
	end, {})

	return React.createElement(
		View,
		{ tag = "size-full col gap-small" },
		{
			OSALink = React.createElement(Text, {
				Text = if v then `<b>{localization.OSACopyReadOnly}</b>` else `<b>{localization.OSACopy4}</b>`,
				RichText = true,
				backgroundStyle = backgroundStyle,
				fontStyle = tokens.Typography.BodySmall,
				textStyle = tokens.Color.Content.Emphasis,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				onActivated = if v then nil else callback,
				onStateChanged = if v then nil else callback2,
				tag = "auto-xy radius-small padding-xsmall",
				LayoutOrder = 2,
			}),
		}
	)
end

return React.memo(OSAReportLink)