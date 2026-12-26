local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local FFlagAddThumbnailSelectorReport = SharedFlags.FFlagAddThumbnailSelectorReport
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local ScrollView = Foundation.ScrollView
local View = Foundation.View
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)
local BeduiAnalytics = require(GenericAbuseReporting.Bedui.Utils.BeduiAnalytics)
local ReportFlowHandler = require(GenericAbuseReporting.Bedui.ReportFlowHandler)
local useAnalyticsContext = require(GenericAbuseReporting.Bedui.Provider.useAnalyticsContext)
local useOnScreenKeyboardHeight = require(GenericAbuseReporting.Common.useOnScreenKeyboardHeight)
local useScrollbarOffset = require(GenericAbuseReporting.Common.useScrollbarOffset)

local sendAnalyticsEvent = BeduiAnalytics.sendAnalyticsEvent
local TelemetryEventType = BeduiAnalytics.TelemetryEventType

local function DynamicReport(props)
	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize
	local state, setState = React.useBinding(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local state3, setState3 = React.useState(Vector2.new(0, 0))
	local scrollbarOffset = useScrollbarOffset(state2, state3)
	local onScreenKeyboardHeight = useOnScreenKeyboardHeight()
	local isKeyboardShowing = onScreenKeyboardHeight.isKeyboardShowing
	local onScreenKeyboardHeight2 = onScreenKeyboardHeight.onScreenKeyboardHeight
	local keyboardPositionY = onScreenKeyboardHeight.keyboardPositionY

	local localization = useLocalization({ reportTitle = "Feature.ReportAbuse.Label.Report" })

	local context = useAnalyticsContext()
	local isReportSubmitted = context.isReportSubmitted

	local result = useSelector(function(p)
		return if p.GlobalGuiInset then p.GlobalGuiInset.top else 0
	end)

	local result2 = React.useMemo(
		function(): number
			if not isKeyboardShowing then
				return 0
			end

			local difference = keyboardPositionY - result

			local y = absoluteSize.Y - difference
			if y <= 0 then
				return 0
			end

			return math.min(y, onScreenKeyboardHeight2)
		end,
		{
			isKeyboardShowing,
			keyboardPositionY,
			onScreenKeyboardHeight2,
			absoluteSize.Y,
			result,
		}
	)

	local yOffset = React.useMemo(function()
		if not isKeyboardShowing then
			return 0
		end

		return -result2
	end, { isKeyboardShowing, result2 })

	React.useEffect(function()
		sendAnalyticsEvent({
			eventType = TelemetryEventType.Rendered,
			context = { abuseVector = props.abuseVector },
		})
	end, { sendAnalyticsEvent, props.abuseVector })

	local onCloseClicked = React.useCallback(function()
		if not isReportSubmitted then
			sendAnalyticsEvent({
				eventType = TelemetryEventType.Abandoned,
				context = context,
			})
		end
		props.onClose()
	end, { isReportSubmitted, sendAnalyticsEvent, context, props.onClose })

	return React.createElement(PartialPageModal, {
		title = localization.reportTitle,
		screenSize = Vector2.new(absoluteSize.X, absoluteSize.Y),
		position = if isKeyboardShowing then UDim2.new(0.5, 0, 1, yOffset) else nil,
		anchorPoint = if isKeyboardShowing then Vector2.new(0.5, 1) else nil,
		onCloseClicked = onCloseClicked,
	}, {
		View = React.createElement(
			View,
			{ tag = "size-full-0 auto-y" },
			{
				ScrollView = React.createElement(ScrollView, {
					Size = state:map(function(vector2: Vector2)
						return UDim2.new(
							1,
							0,
							0,
							math.min(absoluteSize.Y - result2 - 100, math.ceil(vector2.Y))
						)
					end),
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(1, 0, 0, 0),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						VerticalScrollBarInset =
							if FFlagAddThumbnailSelectorReport then Enum.ScrollBarInset.ScrollBar else nil,
					},

					onAbsoluteCanvasSizeChanged = function(scrollingFrame)
						setState2(scrollingFrame.AbsoluteCanvasSize)
					end,
					onAbsoluteWindowSizeChanged = function(p)
						setState3(p.AbsoluteWindowSize)
					end,
				}, {
					Content = React.createElement(View, {
						Size = if FFlagAddThumbnailSelectorReport
							then UDim2.new(0, 0, 0, 0)
							else UDim2.new(0, -scrollbarOffset, 0, 0),
						onAbsoluteSizeChanged = function(guiObject)
							setState(guiObject.AbsoluteSize)
						end,
						tag = "auto-xy padding-x-xxsmall padding-top-medium",
					}, {
						ReportFlowHandler = React.createElement(ReportFlowHandler, {
							targetId = props.targetId,
							abuseVector = props.abuseVector,
							onSubmit = props.onSubmit,
							custom = props.custom,
						}),
					}),
				}),
			}
		),
	})
end

return React.memo(DynamicReport)