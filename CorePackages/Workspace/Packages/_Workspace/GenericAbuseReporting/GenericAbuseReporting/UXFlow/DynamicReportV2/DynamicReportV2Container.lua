local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local CoreGui = game:GetService("CoreGui")

local Dash = require(parent.Dash)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local InlineEventType = require(parent.OnPlatformSurveys.InlineEventType)
local InlineSurvey = require(parent.OnPlatformSurveys.InlineSurvey)
local SurveyEventPublisher = require(parent.OnPlatformSurveys.SurveyEventPublisher)
local WebViewEventType = require(parent.OnPlatformSurveys.WebViewEventType)

local DialogSize = Foundation.Enums.DialogSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local OverlayProvider = Foundation.OverlayProvider
local Sheet = Foundation.Sheet
local useIsSpatial = Responsive.useIsSpatial

local AbuseReportErrorBoundary = require(GenericAbuseReporting.BeduiV2.Components.AbuseReportErrorBoundary)
local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local DynamicReportV2Error = require(script.Parent.DynamicReportV2Error)
local DynamicReportV2Loading = require(script.Parent.DynamicReportV2Loading)
local fetchConfigWithAttributes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.fetchConfigWithAttributes)
local getNewRunId = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.reducer).getNewRunId
local AbuseReportContent = require(script.Parent.AbuseReportContent)
local sendBoundaryErrorTelemetry = require(GenericAbuseReporting.BeduiV2.Analytics.sendBoundaryErrorTelemetry)
local useFocusNavigationRefs = require(GenericAbuseReporting.BeduiV2.Hooks.FocusNavigation.useFocusNavigationRefs)
local useVrOverlay = require(GenericAbuseReporting.BeduiV2.Hooks.useVrOverlay)

local formatErrorDetailForAnalytics = analyticsService.formatErrorDetailForAnalytics
local sendAnalyticsEvent = analyticsService.sendAnalyticsEvent
local TelemetryEventType = analyticsService.TelemetryEventType

local defineFastFlag = game:DefineFastFlag("FixDynamicReportV2VRAsync", false)
local FFlagEnableInlineSurveyOnUserReport = require(parent.SharedFlags).FFlagEnableInlineSurveyOnUserReport
local FFlagSurvBloxEventTypeEnabled = require(parent.SharedFlags).FFlagSurvBloxEventTypeEnabled
local FFlagAbuseReportAttributes = require(parent.SharedFlags).FFlagAbuseReportAttributes
local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local function DynamicReportV2Container(props)
	local roactService = useRoactService(RoactNetworking)
	local rawConfig, setRawConfig = React.useState(nil)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(true)
	local targetId = if FFlagAbuseReportAttributes then props.analyticsTargetId else props.targetId
	local ref
	if FFlagAbuseReportAttributes then
		ref = React.useRef(targetId)
		ref.current = targetId
	end

	local state3, setState3
	local ref2
	if FFlagEnableInlineSurveyOnUserReport then
		state3, setState3 = React.useState(false)

		ref2 = React.useRef(false)
	end

	local v = if FFlagAbuseReportAttributes then props.attributes else props.targetId
	if FFlagAbuseReportAttributes then
		local ref3 = React.useRef(props.attributes)
		if not Dash.shallowEqual(ref3.current, props.attributes) then
			ref3.current = props.attributes
		end
		v = ref3.current or false
	end

	React.useEffect(function()
		local flag = false
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		local configWithAttributes = fetchConfigWithAttributes(
			roactService,
			props.abuseVector,
			if FFlagAbuseReportAttributes then props.attributes else { targetId = props.targetId }
		)

		configWithAttributes:andThen(function(p)
			if flag then
				return
			end

			local responseBody = p.responseBody
			local load_duration_ms = DateTime.now().UnixTimestampMillis - unixTimestampMillis
			setRawConfig(responseBody)
			sendAnalyticsEvent({
				abuse_vector = props.abuseVector,
				target_id = if FFlagAbuseReportAttributes then ref.current else props.targetId,
				run_id = "unknown",
				total_duration = 0,
				path = {},
				config_name = responseBody.name,
			}, {
				sub_event_type = TelemetryEventType.ConfigLoaded,
				config_load_detail = {
					load_duration_ms = load_duration_ms,
					cache_hit = false,
					retry_count = 0,
				},
			})
		end)
			:catch(function(err)
				if flag then
					return
				end
				warn("Failed to fetch Dynamic Report V2 config:", err)
				setState(true)
				sendAnalyticsEvent({
					abuse_vector = props.abuseVector,
					target_id = if FFlagAbuseReportAttributes then ref.current else props.targetId,
					run_id = getNewRunId(),
					total_duration = 0,
					path = {},
				}, {
					sub_event_type = TelemetryEventType.Error,
					error_detail = if FFlagAbuseReportImproveErrorEvents
						then formatErrorDetailForAnalytics("Failed to fetch config", err)
						else {
							error_message = "Failed to fetch config: "
								.. Dash.pretty(err, { depth = 10, multiline = true }),
						},
				})
			end)
		return function()
			flag = true
		end
	end, { roactService, props.abuseVector, v })

	local ref3 = React.useRef(nil)

	local ref4 = React.useRef(false)

	local ref5
	local onFinish
	local callback
	local onEligible
	local onClose
	if FFlagEnableInlineSurveyOnUserReport then
		ref5 = React.useRef(false)

		onFinish = React.useCallback(function(p)
			if p.didSubmit then
				ref5.current = true
				if props.onSubmit then
					props.onSubmit()
				end
			end
		end, { props.onSubmit })

		callback = React.useCallback(function()
			if FFlagSurvBloxEventTypeEnabled then
				SurveyEventPublisher.publishSurveyEvent(WebViewEventType.ReportSubmitted)
			end
		end, {})

		onEligible = React.useCallback(function()
			ref2.current = true
		end, {})

		onClose = React.useCallback(function()
			if not ref2.current then
				callback()
			end
			props.onClose()
		end, { callback, props.onClose })
	end

	local onClose2 = React.useCallback(function()
		ref4.current = true
		setState2(false)
	end, {})

	local onClose3 = React.useCallback(function()
		if not ref4.current and ref3.current then
			ref3.current.requestClose()
		end
		setState2(false)

		if FFlagEnableInlineSurveyOnUserReport then
			if not ref5.current then
				props.onClose()
				return
			end

			if props.abuseVector == AbuseVector.UserProfile then
				setState3(true)
				return
			end
			callback()
		end

		props.onClose()
	end, { props.onClose, props.abuseVector, callback })

	local onResolveError = React.useCallback(function()
		setState(true)
	end, {})

	local onError = React.useCallback(function(err)
		warn("AbuseReportErrorBoundary caught:", err)
		sendBoundaryErrorTelemetry(err, {
			abuse_vector = props.abuseVector,
			target_id = targetId,
		})
		setState(true)
	end, { props.abuseVector, targetId })

	local focusNavigationRefs = useFocusNavigationRefs(FocusNavigableSurfaceIdentifierEnum.CentralOverlay, function()
		setState2(false)
	end)
	local state4, setState4 = React.useState(true)
	local takeoverFocus = React.useCallback(function(flag: boolean)
		setState4(not flag)
	end, {})
	local ref6 = React.useCallback(function(p)
		local current = if state4 then p else nil

		if typeof(focusNavigationRefs) == "function" then
			focusNavigationRefs(current)
		elseif focusNavigationRefs and typeof(focusNavigationRefs) == "table" then
			focusNavigationRefs.current = current
		end
	end, { state4, focusNavigationRefs })

	local vrCentralOverlay = CoreGui:FindFirstChild("VRCentralOverlay")

	local centralOverlay_SurfaceGui
	if vrCentralOverlay then
		centralOverlay_SurfaceGui = vrCentralOverlay:FindFirstChild("CentralOverlay_SurfaceGui")
	end

	local isSpatial = useIsSpatial()
	local gui = if defineFastFlag then useVrOverlay() else centralOverlay_SurfaceGui

	local sheet = React.createElement(Sheet.Root, {
		centerSheetHeight = 1,
		isOpen = state2,
		onClose = onClose3,
		preferCenterSheet = true,
		snapPoints = { 0.9 },
		size = DialogSize.Medium,
		ref = ref6,
	}, {
		AbuseReportDialog = if rawConfig and not state
			then React.createElement(AbuseReportErrorBoundary, { onError = onError }, {
				AbuseReportContent = React.createElement(AbuseReportContent, {
					ref = ref3,
					rawConfig = rawConfig,
					abuseVector = props.abuseVector,
					analyticsTargetId = targetId,
					onClose = onClose2,
					open = state2,
					takeoverFocus = takeoverFocus,
					onResolveError = onResolveError,
					onCustomSubmit = props.onCustomSubmit,
					clientActionHandlers = props.clientActionHandlers,
					onFinish = onFinish,
				}),
			})
			else nil,

		LoadingDialog = if not rawConfig and not state then React.createElement(DynamicReportV2Loading, nil) else nil,

		ErrorDialog = if state then React.createElement(DynamicReportV2Error, nil) else nil,
	})

	if defineFastFlag and isSpatial and not gui then
		return nil
	end

	if FFlagEnableInlineSurveyOnUserReport and state3 then
		return React.createElement(OverlayProvider, { gui = gui }, {
			Survey = React.createElement(InlineSurvey, {
				eventType = InlineEventType.UserReportButtonClicked,
				onEligible = onEligible,
				onClose = onClose,
			}),
		})
	end

	return React.createElement(OverlayProvider, { gui = gui }, { Sheet = sheet })
end

return React.memo(DynamicReportV2Container)