local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")

local AppLinking = require(parent.RoactServiceTags).AppLinking
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local ControlState = Foundation.Enums.ControlState
local getIconRichText = Foundation.Utility.getIconRichText
local IconName = Foundation.Enums.IconName
local Text = Foundation.Text
local View = Foundation.View

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local NotificationType = AbuseReportBeduiTypes.NotificationType

local function fn(p)
	local roactService = useRoactService(AppLinking)
	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local onActivated = React.useCallback(function()
		if appPolicy then
			local success, result = pcall(function()
				return HttpService:JSONEncode({
					title = p.component.link.label,
					presentationStyle = nil,
					visible = true,
					url = p.component.link.url,
				})
			end)
			if not success then
				warn("Failed to encode notification data for bedui webview link")
				return
			end
			GuiService:BroadcastNotification(result, NotificationType.OpenCustomWebView)
		else
			roactService:openURL(p.component.link.url)
		end
	end, { p.component.link.label, p.component.link.url })

	local state, setState = React.useBinding(false)

	local text = React.useMemo(function()
		return p.component.link.linkButtonLabel .. ` {getIconRichText(IconName.ArrowUpRightFromSquare)}`
	end, { p.component.link.linkButtonLabel })

	local onStateChanged = React.useCallback(function(p)
		if p == ControlState.Hover then
			setState(true)
		else
			setState(false)
		end
	end, {})

	return React.createElement(
		View,
		{
			tag = "size-full-0 auto-y",
			LayoutOrder = p.layoutOrder,
		},
		React.createElement(Text, {
			Text = state:map(function(value)
				return if value then `<u>{text}</u>` else text
			end),
			RichText = true,
			onActivated = onActivated,
			onStateChanged = onStateChanged,
			tag = "auto-xy padding-xsmall text-body-small text-wrap text-align-x-left radius-medium",
		})
	)
end

return React.memo(fn)