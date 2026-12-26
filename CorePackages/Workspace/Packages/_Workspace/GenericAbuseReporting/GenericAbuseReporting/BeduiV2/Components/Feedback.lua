local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local AlertSeverity = Foundation.Enums.AlertSeverity
local FeedbackAlert = Foundation.FeedbackAlert
local View = Foundation.View

local AbuseReportAnalyticsContext = require(GenericAbuseReporting.BeduiV2.Analytics.AbuseReportAnalyticsContext)
local analyticsService = require(GenericAbuseReporting.BeduiV2.Analytics.analyticsService)

local TelemetryEventType = analyticsService.TelemetryEventType
local useAbuseReportAnalytics = AbuseReportAnalyticsContext.useAbuseReportAnalytics

local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local state = Motion.createState(
	{ groupTransparency = 1, position = UDim2.new(0, 0, -0.5, 0), sizeY = 0 },
	{ default = Motion.transition(Motion.TransitionPreset.Default, { duration = 0.15 }) }
)
local severities = {
	error = AlertSeverity.Error,
	warning = AlertSeverity.Warning,
	info = AlertSeverity.Info,
	success = AlertSeverity.Success,
}

local function Feedback(props)
	local presence = Motion.usePresence()
	local motion, fn = Motion.useMotion(state)
	local ref = React.useRef(0)
	local ref2 = React.useRef(presence.isPresent)
	local sendEvent = useAbuseReportAnalytics().sendEvent

	React.useEffect(function()
		if not severities[props.severity] then
			sendEvent({
				sub_event_type = TelemetryEventType.Error,
				error_detail = if FFlagAbuseReportImproveErrorEvents
					then {
						error_message = "feedback missing correct severity",
						error_metadata = { received_severity = props.severity },
					}
					else {
						error_message = "feedback missing correct severity, received type: " .. tostring(props.severity),
					},
			})
		end
	end, { props.severity, sendEvent })

	React.useEffect(function()
		ref2.current = presence.isPresent
	end, { presence.isPresent })

	React.useEffect(function()
		if presence.isPresent then
			if ref.current > 0 then
				fn({
					groupTransparency = 0,
					position = UDim2.new(0, 0, 0, 1),
					sizeY = ref.current + 2 + (props.bottomMargin or 0),
				})
			end
		else
			fn({
				groupTransparency = 1,
				position = UDim2.new(0, 0, -0.5, 0),
				sizeY = 0,
			}, {
				onAnimationComplete = function(p)
					if p == true then
						presence.onExitComplete()
					end
				end,
			})
		end
	end, { presence.isPresent, fn, presence.onExitComplete, props.bottomMargin })

	local callback = React.useCallback(function(guiObject)
		local y = guiObject.AbsoluteSize.Y
		if y <= 0 or y == ref.current then
			return
		end

		ref.current = y

		if ref2.current then
			fn({
				groupTransparency = 0,
				position = UDim2.new(0, 0, 0, 1),
				sizeY = y + 2 + (props.bottomMargin or 0),
			})
		end
	end, { fn, props.bottomMargin })

	local maxWidth = props.maxWidth
	return React.createElement(View, {
		Size = motion.sizeY:map(function(yOffset: number): UDim2
			if maxWidth ~= nil then
				return UDim2.new(0, maxWidth, 0, yOffset)
			end
			return UDim2.new(1, 0, 0, yOffset)
		end),
		ClipsDescendants = true,
		LayoutOrder = props.layoutOrder,
	}, {
		Content = React.createElement("CanvasGroup", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			GroupTransparency = motion.groupTransparency,
			Position = motion.position,
			[React.Change.AbsoluteSize] = callback,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 1),
				PaddingBottom = UDim.new(0, 1),
				PaddingLeft = UDim.new(0, 1),
				PaddingRight = UDim.new(0, 1),
			}),
			Alert = React.createElement(FeedbackAlert, {
				severity = severities[props.severity] or AlertSeverity.Info,
				title = props.title,
				subtitle = props.subtitle,
				onClose = props.onClose,
			}),
		}),
	})
end

return React.memo(Feedback)