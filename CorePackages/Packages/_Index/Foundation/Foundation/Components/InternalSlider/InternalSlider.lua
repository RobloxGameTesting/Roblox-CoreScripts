local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)

local InputMode = require(Foundation.Utility.Input.InputMode)

local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useLastInputMode = require(Foundation.Utility.Input.useLastInputMode)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local CursorType = require(Foundation.Enums.CursorType)

local InputSize = require(Foundation.Enums.InputSize)

local Orientation = require(Foundation.Enums.Orientation)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local Visibility = require(Foundation.Enums.Visibility)

local CursorComponent = require(Foundation.Providers.Cursor.CursorComponent)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local getKnobSize = require(Foundation.Components.Knob.getKnobSize)
local useTokens = require(Foundation.Providers.Style.useTokens)

local SizeAnchor = require(script.Parent.SizeAnchor)
local SliderThumb = require(script.Parent.SliderThumb)
local getKnobVisibility = require(script.Parent.getKnobVisibility)
local useSliderCapture = require(script.Parent.useSliderCapture)
local useSliderPointerDrag = require(script.Parent.useSliderPointerDrag)
local useSliderThumbs = require(script.Parent.useSliderThumbs)

local v = {
	range = NumberRange.new(0, 1),
	size = InputSize.Medium,
	width = UDim.new(1, 0),
	orientation = Orientation.Horizontal,
	isDisabled = false,
	isContained = false,
	knobVisibility = Visibility.Auto,
	testId = "--foundation-internal-slider",
}

local selectionGroup = {
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
}

local escapes = {
	SelectionBehaviorLeft = Enum.SelectionBehavior.Escape,
	SelectionBehaviorRight = Enum.SelectionBehavior.Escape,
	SelectionBehaviorUp = Enum.SelectionBehavior.Escape,
	SelectionBehaviorDown = Enum.SelectionBehavior.Escape,
}

local vector2 = Vector2.new(0.5, 0.5)

local function noop() end

local function getFullBounds(): (number, number)
	return 0, 1
end
local function InternalSlider(p, p2)
	local result = withDefaults(p, v)
	local isVertical = result.orientation == Orientation.Vertical
	local tokens = useTokens()
	local presentationContext = PresentationContext.usePresentationContext()
	local lastInputMode = useLastInputMode()

	local ref = React.useRef(nil)
	React.useImperativeHandle(p2, function()
		return ref.current
	end, {})

	local knobSize = getKnobSize(tokens, result.size)

	local ref2 = React.useRef(Vector2.new(knobSize.X.Offset, knobSize.Y.Offset))
	local getKnobScale = React.useCallback(function()
		local current = ref.current
		if current and current.AbsoluteSize.X > 0 and current.AbsoluteSize.Y > 0 then
			return ref2.current / current.AbsoluteSize
		end
		return Vector2.zero
	end, {})
	local knobScale, setKnobScale = React.useBinding(Vector2.zero)
	local callback = React.useCallback(function()
		setKnobScale(getKnobScale())
	end, { getKnobScale })
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		ref2.current = guiObject.AbsoluteSize
		callback()
	end, { callback })
	local onAbsoluteSizeChanged2 = React.useCallback(function(p)
		callback()
		if result.onAbsoluteSizeChanged then
			result.onAbsoluteSizeChanged(p)
		end
	end, { callback, result.onAbsoluteSizeChanged })

	local sliderThumbs = useSliderThumbs({
		thumbs = result.thumbs,
		range = result.range,
		step = result.step,
		onValueChanged = result.onValueChanged,
		knobScale = knobScale,
		getKnobScale = getKnobScale,
		isVertical = isVertical,
		isContained = result.isContained,
	})

	local getValue = if Flags.FoundationSliderSharedCapture
		then React.useCallback(function(key: number)
			return result.thumbs[key].value:getValue()
		end, { result.thumbs })
		else nil

	local onStep = if Flags.FoundationSliderSharedCapture
		then React.useCallback(function(p: number, p3: number)
			sliderThumbs.updateThumbValue(p, sliderThumbs.clampToNeighbors(p, p3))
		end, { sliderThumbs.updateThumbValue, sliderThumbs.clampToNeighbors })
		else nil

	local sliderCapture = useSliderCapture({
		thumbCount = if Flags.FoundationSliderSharedCapture then #result.thumbs else nil,
		getValue = getValue,
		onStep = onStep,
		thumbs = if Flags.FoundationSliderSharedCapture then nil else result.thumbs,
		updateThumbValue = if Flags.FoundationSliderSharedCapture then nil else sliderThumbs.updateThumbValue,
		clampToNeighbors = if Flags.FoundationSliderSharedCapture then nil else sliderThumbs.clampToNeighbors,
		rootRef = ref,
		range = result.range,
		step = result.step,
		isVertical = isVertical,
		isDisabled = result.isDisabled,
		lastInputMode = lastInputMode,
		onCaptureStarted = result.onDragStarted,
		onCaptureEnded = result.onDragEnded,
	})

	local sliderPointerDrag = useSliderPointerDrag({
		thumbs = result.thumbs,
		rootRef = ref,
		isVertical = isVertical,
		getThumbTrackFraction = sliderThumbs.getThumbTrackFraction,
		seekThumbToTrackFraction = sliderThumbs.seekThumbToTrackFraction,
		setActiveIndex = sliderCapture.setActiveIndex,
		onDragStarted = result.onDragStarted,
		onDragEnded = result.onDragEnded,
	})

	local isSelected = lastInputMode == InputMode.Directional and sliderCapture.isSelected

	local isDragEnabled = lastInputMode ~= InputMode.Directional
	local knobVisibility = getKnobVisibility({
		knobVisibility = result.knobVisibility,
		controlState = sliderCapture.controlState,
		isDisabled = result.isDisabled,
		isSelected = sliderCapture.isSelected,
		isDragging = sliderPointerDrag.draggedIndex ~= nil,
	})

	local udim = UDim.new(0, knobSize.X.Offset)

	local udim_2
	if isVertical then
		udim_2 = UDim2.new(udim, result.width)
	else
		udim_2 = UDim2.new(result.width, udim)
	end

	local children = {
		FocusTarget = React.createElement(
			View,
			{
				Size = UDim2.fromScale(1, 1),
				stateLayer = { affordance = StateLayerAffordance.None },
				cursor = if sliderCapture.isCaptured then CursorType.Invisible else nil,
				onStateChanged = sliderCapture.onStateChanged,
				isDisabled = result.isDisabled,
				ref = sliderCapture.focusTargetRef,
				ZIndex = 0,
				testId = `{result.testId}--focus-target`,
			},
			{
				DragDetector = if isSelected
					then nil
					else React.createElement("UIDragDetector", {
						DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
						[React.Event.DragStart] = sliderPointerDrag.onTrackDragStarted,
						[React.Event.DragContinue] = sliderPointerDrag.onTrackDrag,
						[React.Event.DragEnd] = sliderPointerDrag.onTrackDragEnded,
						SelectionModeDragSpeed = UDim2.new(),
						Enabled = not result.isDisabled,
					}),
				SizeAnchor = if Flags.FoundationSliderAutoSizeFix then React.createElement(SizeAnchor) else nil,
			}
		),
		Track = React.createElement(
			React.Fragment,
			nil,
			if result.renderTrack then result.renderTrack(sliderThumbs.span) else result.children
		),
		SelectionCursor = if sliderCapture.isCaptured
			then React.createElement(
				View,
				{
					Size = knobScale:map(function(vector: Vector2)
						return UDim2.fromScale(vector.X, vector.Y)
					end),
					AnchorPoint = vector2,
					Position = sliderThumbs.positions[sliderCapture.activeThumbIndex],
					ZIndex = 3,
					selection = { Selectable = true },

					selectionGroup = selectionGroup,
					cursor = CursorType.Invisible,
					onStateChanged = noop,
					ref = sliderCapture.captureTargetRef,
					testId = `{result.testId}--selection-cursor`,
				},
				{
					Cursor = React.createElement(CursorComponent, {
						isVisible = true,
						cornerRadius = UDim.new(0.5, 0),
						offset = tokens.Padding.XSmall,
						borderWidth = tokens.Stroke.Thicker,
						colorNamespace = presentationContext.colorNamespace,
					}),
				}
			)
			else nil,
	}

	for draggedIndex, thumb in result.thumbs do
		children[`Thumb{draggedIndex}`] = React.createElement(SliderThumb, {
			trackRef = ref,
			fraction = sliderThumbs.trackFractions[draggedIndex],
			isVertical = isVertical,
			AnchorPoint = vector2,
			Position = sliderThumbs.positions[draggedIndex],
			Visible = knobVisibility,
			isDisabled = result.isDisabled,
			isDragEnabled = isDragEnabled,
			knob = result.renderThumb(draggedIndex, {
				isVisible = knobVisibility,
				isDragging = sliderPointerDrag.draggedIndex == draggedIndex,
			}),
			onSeek = function(p: number)
				sliderThumbs.seekThumbToTrackFraction(draggedIndex, p)
			end,
			getBounds = getFullBounds,
			onDragStarted = function()
				sliderPointerDrag.onThumbDragStarted(draggedIndex)
			end,
			onDragEnded = sliderPointerDrag.onThumbDragEnded,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			testId = thumb.testId,
		})
	end

	local props = withCommonProps(result, {
		Size = udim_2,
		GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
		selectionGroup = if sliderCapture.isCaptured then selectionGroup else escapes,
		ref = ref,
	})
	props.onAbsoluteSizeChanged = onAbsoluteSizeChanged2

	return React.createElement(View, props, children)
end

return React.forwardRef(InternalSlider)