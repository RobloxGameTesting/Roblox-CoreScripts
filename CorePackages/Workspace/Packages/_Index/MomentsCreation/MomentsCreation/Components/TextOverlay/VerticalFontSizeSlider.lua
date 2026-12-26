local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local GuiService = game:GetService("GuiService")

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Knob = Foundation.Knob
local Slider = Foundation.Slider
local View = Foundation.View

local useCallback = React.useCallback
local useMemo = React.useMemo
local useRef = React.useRef
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign

local FFlagMomentsTextOverlayFontSliderTouchArea = require(MomentsCreation.Flags.FFlagMomentsTextOverlayFontSliderTouchArea)

local FontSizeTouchArea = require(MomentsCreation.Components.TextOverlay.FontSizeTouchArea)
local computeRotatedTrackFraction = require(MomentsCreation.Utils.computeRotatedTrackFraction)

local Constants = require(MomentsCreation.Constants)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local MinFontSize = Constants.TextOverlay.MinFontSize

local TreatmentMaxFontSize = Constants.TextOverlay.TreatmentMaxFontSize

local function toGuiInputPosition(vector2: Vector2, current)
	local screenGui = current:FindFirstAncestorWhichIsA("ScreenGui")
	if screenGui == nil or not screenGui.IgnoreGuiInset then
		return vector2
	end
	local v
	if screenGui.ScreenInsets == Enum.ScreenInsets.DeviceSafeInsets then
		v = Enum.ScreenInsets.DeviceSafeInsets
	else
		v = Enum.ScreenInsets.None
	end
	return vector2 + GuiService:GetInsetArea(v).Min
end

local function VerticalFontSizeSlider(props)
	local controller = props.controller
	local tokens = useTokens()
	local deviceInsets = useDeviceInsets()

	local computed = useMemo(function()
		return Signals.createComputed(function(p)
			local activeSession = controller.getActiveSession(p)
			local draft = if activeSession ~= nil then activeSession.getDraft(p) else nil
			local v = draft and draft[1]
			return if v ~= nil then v.textOverlayStyle.fontSize else Constants.TextOverlay.DefaultFontSize
		end)
	end, { controller })
	local signalState = useSignalState(computed)

	local onValueChanged = useCallback(function(fontSize: number)
		local activeSession = controller.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end
		activeSession.update({ Dash.joinDeep(v, { textOverlayStyle = { fontSize = fontSize } }) })
	end, { controller })

	local onDragStarted = useCallback(function()
		if FFlagMomentsTextOverlayV2Redesign then
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayFontSizeSliderUsed,
				makeCreationEventFields.makeTextOverlayEventFields()
			)
		end
	end, {})

	local touchAreaRef
	local onDragStarted2
	local onDrag
	if FFlagMomentsTextOverlayFontSliderTouchArea then
		local ref = useRef(nil)
		touchAreaRef = ref
		local callback = useCallback(function(vector2: Vector2)
			local current = ref.current
			if current == nil then
				return
			end
			local rotatedTrackFraction = computeRotatedTrackFraction(
				toGuiInputPosition(vector2, current),
				current.AbsolutePosition + current.AbsoluteSize / 2,
				current.AbsoluteSize.X,
				current.AbsoluteRotation
			)
			onValueChanged(MinFontSize + rotatedTrackFraction * (TreatmentMaxFontSize - MinFontSize))
		end, { onValueChanged })

		onDragStarted2 = useCallback(function(_, vector2: Vector2)
			onDragStarted()
			callback(vector2)
		end, { onDragStarted, callback })
		onDrag = useCallback(function(_, vector2: Vector2)
			callback(vector2)
		end, { callback })
	end

	local clamped = math.clamp(props.mediaHeight * 0.45, 140, 320)

	return React.createElement(View, {
		tag = {
			["anchor-center-center"] = true,
			["auto-xy"] = not FFlagMomentsTextOverlayFontSliderTouchArea,
		},
		Size = if FFlagMomentsTextOverlayFontSliderTouchArea then UDim2.fromOffset(clamped, 48) else nil,

		Position = UDim2.new(1, -(math.max(deviceInsets.right, tokens.Padding.XLarge) + tokens.Padding.Medium), 0.5, 0),
		Rotation = -90,
		ZIndex = 10,
	}, {
		Slider = React.createElement(Slider, {
			knob = React.createElement(Knob, { size = Foundation.Enums.InputSize.Large }),
			knobVisibility = Foundation.Enums.Visibility.Always,
			onDragStarted = onDragStarted,
			onValueChanged = onValueChanged,
			size = Foundation.Enums.InputSize.XSmall,
			range = NumberRange.new(MinFontSize, TreatmentMaxFontSize),
			value = math.clamp(signalState, MinFontSize, TreatmentMaxFontSize),
			variant = Foundation.Enums.SliderVariant.Standard,
			width = UDim.new(0, clamped),
			AnchorPoint = if FFlagMomentsTextOverlayFontSliderTouchArea then Vector2.new(0.5, 0.5) else nil,
			Position = if FFlagMomentsTextOverlayFontSliderTouchArea then UDim2.fromScale(0.5, 0.5) else nil,
			testId = "--social-moments-creation-slider-font-size",
		}),

		TouchArea = if FFlagMomentsTextOverlayFontSliderTouchArea
			then React.createElement(FontSizeTouchArea, {
				touchAreaRef = touchAreaRef,
				onDragStarted = onDragStarted2,
				onDrag = onDrag,
				ZIndex = 2,
			})
			else nil,
	})
end

return VerticalFontSizeSlider