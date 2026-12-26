local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)
local inExpSceneSelectionAdapter = require(script.Parent.inExpSceneSelectionAdapter)
local getIsInExpSceneSelectionAvailable = require(script.Parent.getIsInExpSceneSelectionAvailable)
local LayoutSlots = require(GenericAbuseReporting.BeduiV2.Components.LayoutSlots)
local TextWithTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.TextWithTranslation)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)

local SubmitSource = analyticsService.SubmitSource
local TelemetryEventType = analyticsService.TelemetryEventType
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics
local useLayoutSlots = LayoutSlots.useLayoutSlots

local function InExpSceneSelectionNode(props)
	local input, setInput = React.useState(props.loadingText)
	local sendEvent = useAbuseReportAnalytics().sendEvent

	local layoutSlots = useLayoutSlots()
	local layout = layoutSlots.Layout
	local title = layoutSlots.Title

	local ref = React.useRef(props)
	ref.current = props

	local ref2 = React.useRef(sendEvent)
	ref2.current = sendEvent

	React.useEffect(function()
		if not getIsInExpSceneSelectionAvailable() then
			ref2.current({
				sub_event_type = TelemetryEventType.SceneCaptureResult,
				scene_capture_detail = {
					exit_reason = "unavailable",
					success = false,
				},
			})
			local current = ref.current
			if current.onFailure then
				current.onFailure()
			else
				setInput(current.errorText)
			end
			return
		end

		local connection
		connection = inExpSceneSelectionAdapter.subscribeOnceToExitReason(function(p)
			connection = nil
			ref2.current({
				sub_event_type = TelemetryEventType.SceneCaptureResult,
				scene_capture_detail = {
					exit_reason = p.reason,
					success = p.reason == "submit",
				},
			})
			local current = ref.current
			if p.reason == "submit" then
				if current.onExternalSubmit then
					current.onExternalSubmit(SubmitSource.SceneSelection)
				end
				if current.onNext then
					current.onNext()
				end
			elseif current.goBack then
				current.goBack()
			end
		end)

		local success = pcall(inExpSceneSelectionAdapter.start)
		if not success then
			ref2.current({
				sub_event_type = TelemetryEventType.SceneCaptureResult,
				scene_capture_detail = {
					exit_reason = "start_failed",
					success = false,
				},
			})
			if connection then
				connection:Disconnect()
				connection = nil
			end
			local current = ref.current
			if current.onFailure then
				current.onFailure()
			else
				setInput(current.errorText)
			end
		end

		return function()
			if connection then
				connection:Disconnect()
				connection = nil
			end
		end
	end, {})

	return React.createElement(layout, {
		body = React.createElement(React.Fragment, nil, {
			Title = React.createElement(title, {
				input = props.title,
				layoutOrder = 1,
			}),
			Message = if input
				then React.createElement(TextWithTranslation, {
					input = input,
					tag = "size-full-0 auto-y text-body-small",
					layoutOrder = 2,
				})
				else nil,
		}),
	})
end

return React.memo(InExpSceneSelectionNode)