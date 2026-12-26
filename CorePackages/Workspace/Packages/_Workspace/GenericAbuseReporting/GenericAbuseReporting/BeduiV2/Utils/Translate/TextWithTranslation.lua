local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ControlState = Foundation.Enums.ControlState
local Text = Foundation.Text

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local useOpenLink = require(GenericAbuseReporting.BeduiV2.Hooks.useOpenLink)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local TelemetryEventType = analyticsService.TelemetryEventType
local useOptionalAbuseReportAnalytics = AbuseReportAnalyticsContext.useOptionalAbuseReportAnalytics

local FFlagAbuseReportTranslateColorWrapper = require(GenericAbuseReporting.Flags.FFlagAbuseReportTranslateColorWrapper)
local defineFastFlag = game:DefineFastFlag("AddFontStyleToTextWithTranslation", false)

local function TextWithTranslation(props)
	local translateIntoString = useArTranslation().translateIntoString
	local translateIntoRichTextString = useArTranslation().translateIntoRichTextString
	local openLink = useOpenLink()
	local state, setState = React.useState(false)

	local optionalAbuseReportAnalytics = useOptionalAbuseReportAnalytics()
	local sendEvent = if optionalAbuseReportAnalytics then optionalAbuseReportAnalytics.sendEvent else nil

	local v = FFlagAbuseReportTranslateColorWrapper and state
	local v2, v3 = React.useMemo(function()
		return translateIntoRichTextString(props.input, v)
	end, { props.input, translateIntoRichTextString, v })

	local callback = React.useCallback(
		function()
			local href
			if v3 ~= nil then
				href = v3.href
			end
			if sendEvent and href then
				sendEvent({
					sub_event_type = TelemetryEventType.LinkOpened,
					link_detail = {
						href = href,
						link_id = props.linkId,
						source = props.linkSource,
					},
				})
			end
			openLink(translateIntoString(props.input), href)
		end,
		{
			v3,
			props.input,
			openLink,
			translateIntoString,
			sendEvent,
			props.linkId,
			props.linkSource,
		}
	)

	local callback2 = React.useCallback(function(p)
		if p == ControlState.Hover then
			setState(true)
		else
			setState(false)
		end
	end, {})

	return React.createElement(Text, {
		Text = if state and not FFlagAbuseReportTranslateColorWrapper then `<u>{v2}</u>` else v2,
		RichText = true,
		TextWrapped = true,

		TextXAlignment = Enum.TextXAlignment.Left,
		fontStyle = if defineFastFlag then props.fontStyle else nil,
		tag = props.tag,
		LayoutOrder = props.layoutOrder,
		onActivated = if v3 ~= nil then callback else nil,
		onStateChanged = if v3 ~= nil then callback2 else nil,
	})
end

return React.memo(TextWithTranslation)