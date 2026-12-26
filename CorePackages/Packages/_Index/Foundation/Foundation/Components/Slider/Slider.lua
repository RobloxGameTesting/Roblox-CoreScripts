local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local Constants = require(Foundation.Constants)

local GuiService = require(Foundation.Utility.Wrappers.Services).GuiService
local InputMode = require(Foundation.Utility.Input.InputMode)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useBindable = require(Foundation.Utility.useBindable)
local useLastInputMode = require(Foundation.Utility.Input.useLastInputMode)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local calculateSliderFraction = require(Foundation.Components.InternalSlider.calculateSliderFraction)
local calculateSliderStepValue = require(Foundation.Components.InternalSlider.calculateSliderStepValue)
local calculateSliderValueFraction = require(Foundation.Components.InternalSlider.calculateSliderValueFraction)
local getGuiInputPosition = require(Foundation.Components.InternalSlider.getGuiInputPosition)
local getSelectionEntryDirection = require(Foundation.Components.InternalSlider.getSelectionEntryDirection)
local useSliderCaptureKeys = require(Foundation.Components.InternalSlider.useSliderCaptureKeys)
local useSliderDirectionalInput = require(script.Parent.useSliderDirectionalInput)

local InputSize = require(Foundation.Enums.InputSize)

local Visibility = require(Foundation.Enums.Visibility)

local Orientation = require(Foundation.Enums.Orientation)

local SliderVariant = require(Foundation.Enums.SliderVariant)

local SliderType = require(Foundation.Enums.SliderType)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local ControlState = require(Foundation.Enums.ControlState)
local CursorType = require(Foundation.Enums.CursorType)
local InternalSlider = require(Foundation.Components.InternalSlider)
local SizeAnchor = require(Foundation.Components.InternalSlider.SizeAnchor)
local SliderKnob = require(Foundation.Components.InternalSlider.SliderKnob)
local SliderThumb = require(Foundation.Components.InternalSlider.SliderThumb)
local SliderTrack = require(Foundation.Components.InternalSlider.SliderTrack)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local useSliderValue = require(Foundation.Components.InternalSlider.useSliderValue)

local CursorComponent = require(Foundation.Providers.Cursor.CursorComponent)
local Flags = require(Foundation.Utility.Flags)
local Knob = require(Foundation.Components.Knob)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local blendTransparencies = require(Foundation.Utility.blendTransparencies)
local getKnobSize = require(Foundation.Components.Knob.getKnobSize)
local usePresentationContext = PresentationContext.usePresentationContext
local useSliderVariants = require(Foundation.Components.InternalSlider.useSliderVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local v = {
	range = NumberRange.new(0, 1),
	size = InputSize.Medium,
	width = UDim.new(1, 0),
	orientation = Orientation.Horizontal,
	variant = SliderVariant.Standard,
	isDisabled = false,
	isContained = false,
	knobVisibility = Visibility.Auto,
	testId = "--foundation-slider",
}

local value = { colorNamespace = ColorNamespace.Inverse }

local stops = {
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

local selectionGroup = {
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
}

local function Slider(props, ref)
	if Flags.FoundationSliderRebuild then
		local result = withDefaults(props, v)
		local isVertical = result.orientation == Orientation.Vertical
		local isRange = props.type == SliderType.Range
		local tokens = useTokens()
		local sliderVariants = useSliderVariants(tokens, result.size, result.variant, isVertical)

		if Flags.FoundationSliderSharedPieces then
			local sliderValue = useSliderValue(props, result.range, result.testId)

			local renderThumb = React.useCallback(
				function(key: number, p)
					if result.knob then
						if isRange then
							return result.knob
						end
						return React.createElement(View, {
							tag = "size-0-0 auto-xy",
							Visible = p.isVisible,
							testId = `{result.testId}--custom-knob`,
						}, result.knob)
					end

					return React.createElement(SliderKnob, {
						size = result.size,
						variant = sliderVariants.knob,
						isVisible = p.isVisible,
						isDragging = p.isDragging,
						testId = if isRange then `{sliderValue.thumbs[key].testId}--knob` else `{result.testId}--knob`,
					})
				end,
				{ result.knob, result.size, result.testId, isRange, sliderVariants, sliderValue.thumbs }
			)

			local renderTrack = React.useCallback(
				function(thumbSpan)
					return React.createElement(SliderTrack, {
						bar = sliderVariants.bar,
						fill = sliderVariants.fill,
						isRange = isRange,
						thumbSpan = thumbSpan,
						singleValue = sliderValue.singleValue,
						range = result.range,
						isVertical = isVertical,
						testId = result.testId,
					})
				end,
				{ result.range, result.testId, isRange, isVertical, sliderValue.singleValue, sliderVariants }
			)

			return React.createElement(
				InternalSlider,
				withCommonProps(result, {
					thumbs = sliderValue.thumbs,
					onValueChanged = sliderValue.onValueChanged,
					renderThumb = renderThumb,
					renderTrack = renderTrack,
					range = result.range,
					step = result.step,
					size = result.size,
					width = result.width,
					orientation = result.orientation,
					isDisabled = result.isDisabled,
					isContained = result.isContained,
					knobVisibility = result.knobVisibility,
					onDragStarted = result.onDragStarted,
					onDragEnded = result.onDragEnded,
					ref = ref,
				})
			)
		end

		local bindable = useBindable(if props.type == SliderType.Range then 0 else props.value)

		local bindable2 = useBindable(if props.type == SliderType.Range then props.value else NumberRange.new(0))

		local thumbs = React.useMemo(function()
			if isRange then
				return {
					{
						value = bindable2:map(function(range: NumberRange)
							return range.Min
						end),
						testId = `{result.testId}--min`,
					},
					{
						value = bindable2:map(function(range: NumberRange)
							return range.Max
						end),
						testId = `{result.testId}--max`,
					},
				}
			end
			return {
				{
					value = bindable:map(function(value: number)
						return math.clamp(value, result.range.Min, result.range.Max)
					end),
					testId = `{result.testId}--thumb`,
				},
			}
		end, { isRange, bindable2, bindable, result.range.Min, result.range.Max, result.testId })

		local onValueChanged = React.useCallback(function(p: number, p2: number)
			if props.type == SliderType.Range then
				if props.onValueChanged then
					local value = bindable2:getValue()
					props.onValueChanged(
						if p == 1 then NumberRange.new(p2, value.Max) else NumberRange.new(value.Min, p2)
					)
				end
			elseif props.onValueChanged then
				props.onValueChanged(p2)
			end
		end, { props.type, props.onValueChanged, bindable2 })

		local renderThumb = React.useCallback(
			function(key: number, p)
				if result.knob then
					if isRange then
						return result.knob
					end
					return React.createElement(View, {
						tag = "size-0-0 auto-xy",
						Visible = p.isVisible,
						testId = `{result.testId}--custom-knob`,
					}, result.knob)
				end

				local createElement = React.createElement
				local provider = PresentationContext.Provider
				local props = { value = value }
				local reactCreateElement = React.createElement
				local size = result.size
				local style
				if not p.isVisible then
					style = { Color3 = sliderVariants.knob.style.Color3, Transparency = 1 }
				elseif p.isDragging then
					style = sliderVariants.knob.dragStyle
				else
					style = sliderVariants.knob.style
				end
				local stroke

				if sliderVariants.knob.stroke then
					stroke = {
						Color = sliderVariants.knob.stroke.Color,
						Thickness = sliderVariants.knob.stroke.Thickness,
						Transparency = blendTransparencies(
							if typeof(sliderVariants.knob.stroke.Transparency) == "number" then sliderVariants.knob.stroke.Transparency else nil,
							if p.isVisible then 0 else 1
						),
					}
				else
					stroke = nil
				end

				local props2 = {
					size = size,
					style = style,
					stroke = stroke,
					hasShadow = sliderVariants.knob.hasShadow,
					testId = if isRange then `{thumbs[key].testId}--knob` else `{result.testId}--knob`,
				}

				local children = {
					Knob = reactCreateElement(Knob, props2),
				}
				return createElement(provider, props, children)
			end,
			{ result.knob, result.size, result.testId, isRange, sliderVariants, thumbs }
		)

		local renderTrack = React.useCallback(
			function(object)
				local fill = if isRange
					then React.createElement(View, {
						tag = sliderVariants.fill.tag,
						Position = object:map(function(value)
							return value.Position
						end),
						Size = object:map(function(value)
							return value.Size
						end),
						testId = `{result.testId}--fill`,
					}, {
						SizeAnchor = if Flags.FoundationSliderAutoSizeFix then React.createElement(SizeAnchor) else nil,
					})
					else React.createElement(View, {
						tag = sliderVariants.fill.tag,
						AnchorPoint = if isVertical then Vector2.new(0, 1) else nil,
						Position = if isVertical then UDim2.fromScale(0, 1) else nil,
						Size = bindable:map(function(value: number): UDim2
							local sliderValueFraction = calculateSliderValueFraction(value, result.range)
							if isVertical then
								return UDim2.fromScale(1, sliderValueFraction)
							end
							return UDim2.fromScale(sliderValueFraction, 1)
						end),
						testId = `{result.testId}--fill`,
					}, {
						SizeAnchor = if Flags.FoundationSliderAutoSizeFix then React.createElement(SizeAnchor) else nil,
					})

				return React.createElement(View, {
					tag = sliderVariants.bar.tag,
					Size = if isVertical
						then UDim2.new(0, sliderVariants.bar.height, 1, 0)
						else UDim2.new(1, 0, 0, sliderVariants.bar.height),
					testId = `{result.testId}--bar`,
				}, { Fill = fill })
			end,
			{ result.range, result.testId, isRange, isVertical, bindable, sliderVariants }
		)

		return React.createElement(
			InternalSlider,
			withCommonProps(result, {
				thumbs = thumbs,
				onValueChanged = onValueChanged,
				renderThumb = renderThumb,
				renderTrack = renderTrack,
				range = result.range,
				step = result.step,
				size = result.size,
				width = result.width,
				orientation = result.orientation,
				isDisabled = result.isDisabled,
				isContained = result.isContained,
				knobVisibility = result.knobVisibility,
				onDragStarted = result.onDragStarted,
				onDragEnded = result.onDragEnded,
				ref = ref,
			})
		)
	end
	local result = withDefaults(props, v)
	local isVertical = result.orientation == Orientation.Vertical
	local isRange = props.type == SliderType.Range
	local value2 = if props.type == SliderType.Range then 0 else props.value
	local onValueChanged = if props.type ~= SliderType.Range then props.onValueChanged else nil
	local onValueChanged2 = if props.type == SliderType.Range then props.onValueChanged else nil
	local tokens = useTokens()
	local state, setState = React.useState(ControlState.Initialize)
	local state2, setState2 = React.useState(false)
	local visible, setVisible = React.useState(false)
	local state3, setState3
	if Flags.FoundationSliderCapture then
		state3, setState3 = React.useState(false)
	end
	local state4, setState4
	if Flags.FoundationSliderCapture then
		state4, setState4 = React.useState(false)
	end
	local ref2 = if Flags.FoundationSliderCapture then React.useRef(nil) else nil
	local ref3 = if Flags.FoundationSliderCapture then React.useRef(nil) else nil
	local ref4 = if Flags.FoundationSliderCapture then React.useRef(false) else nil
	local ref5 = React.useRef(false)
	local state5, setState5 = React.useState(false)
	local mapped = useBindable(value2):map(function(value)
		return math.clamp(value, result.range.Min, result.range.Max)
	end)

	local bindable = useBindable(if props.type == SliderType.Range then props.value else NumberRange.new(0))

	local ref6 = React.useRef(nil)

	local ref7 = React.useRef(0)
	local minDragTranslation, setMinDragTranslation = React.useBinding(UDim2.new())
	local maxDragTranslation, setMaxDragTranslation = React.useBinding(UDim2.new())
	local callback = React.useCallback(function(yScale: number)
		if isVertical then
			setMinDragTranslation(UDim2.fromScale(0, yScale - 1))
			setMaxDragTranslation(UDim2.fromScale(0, yScale))
		else
			setMinDragTranslation(UDim2.fromScale(-yScale, 0))
			setMaxDragTranslation(UDim2.fromScale(1 - yScale, 0))
		end
	end, { isVertical })

	local ref8 = React.useRef(0)
	local lastInputMode = useLastInputMode()
	local ref9 = React.useRef(nil)
	React.useImperativeHandle(ref, function()
		return ref9.current
	end, {})

	local referenceUIInstance, setReferenceUIInstance = React.useBinding(nil)
	local composedRef = ReactUtils.useComposedRef(ref9, setReferenceUIInstance)

	local sliderVariants = useSliderVariants(tokens, result.size, result.variant, isVertical)

	local style = React.useMemo(function()
		if not visible then
			return { Color3 = sliderVariants.knob.style.Color3, Transparency = 1 }
		elseif state2 and not isRange then
			return sliderVariants.knob.dragStyle
		end
		return sliderVariants.knob.style
	end, { sliderVariants, visible, state2, isRange })

	local isSelected = state == ControlState.Selected
		or state == ControlState.SelectedPressed
		or Flags.FoundationSliderCapture and state3
	local v2 = if Flags.FoundationSliderCapture
		then React.useCallback(function()
			if state3 then
				if isRange then
					setState4(not state4)
				end
			else
				setState3(true)
			end
		end, { state3, isRange, state4 })
		else nil

	if Flags.FoundationSliderCapture then
		useSliderCaptureKeys(isSelected and not result.isDisabled, v2)
	end

	if Flags.FoundationSliderCapture then
		React.useEffect(function()
			if result.isDisabled then
				setState3(false)
			end
		end, { result.isDisabled })

		React.useEffect(function()
			local function redirectDragSelection() -- 1 equivalent call inferred from this helper
				local selectedObject = GuiService.SelectedObject
				local v = selectedObject == ref9.current
					or selectedObject ~= nil
						and ref9.current ~= nil
						and selectedObject:IsDescendantOf(ref9.current)
						and selectedObject ~= ref2.current
						and selectedObject ~= ref3.current

				if v then
					GuiService.SelectedObject = ref2.current
				end
			end
			redirectDragSelection() -- inferred equivalent call

			local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject")
				:Connect(redirectDragSelection)
			return function()
				selectedObjectChangedConnection:Disconnect()
			end
		end, {})

		React.useEffect(function()
			if not state3 then
				return
			end

			GuiService.SelectedObject = ref3.current
			local selectedObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedObject")
				:Connect(function()
					if GuiService.SelectedObject ~= ref3.current then
						setState3(false)
					end
				end)
			return function()
				selectedObjectChangedConnection:Disconnect()
			end
		end, { state3 })
	end

	React.useEffect(
		function()
			if result.isDisabled then
				setVisible(false)
			elseif result.knobVisibility == Visibility.None then
				setVisible(isSelected)
			elseif result.knobVisibility == Visibility.Always then
				setVisible(true)
			else
				setVisible(
					state2
						or state == ControlState.Hover
						or state == ControlState.Selected
						or state == ControlState.Pressed
				)
			end
		end,
		{
			result.knobVisibility,
			state,
			state2,
			result.isDisabled,
			isSelected,
		}
	)

	local callback2 = React.useCallback(function(p: number)
		if p ~= mapped:getValue() and onValueChanged then
			onValueChanged(p)
		end
	end, { mapped, onValueChanged })

	local callback3 = React.useCallback(function(range: NumberRange)
		local value = bindable:getValue()

		if onValueChanged2 and (typeof(value) ~= "NumberRange" or range.Min ~= value.Min or range.Max ~= value.Max) then
			onValueChanged2(range)
		end
	end, { bindable, onValueChanged2 })

	local callback4 = React.useCallback(function(flag: boolean)
		setState5(flag)
		if Flags.FoundationSliderCapture then
			setState4(flag)
		end
		setState2(true)
		if result.onDragStarted then
			result.onDragStarted()
		end
	end, { result.onDragStarted })

	local onDragEnded = React.useCallback(function()
		setState2(false)
		if result.onDragEnded then
			result.onDragEnded()
		end
	end, { result.onDragEnded })

	local onDragStarted = React.useCallback(function()
		callback4(false)
	end, { callback4 })
	local onDragStarted2 = React.useCallback(function()
		callback4(true)
	end, { callback4 })

	local callback5 = React.useCallback(function(x: number)
		return math.clamp((x - result.range.Min) / (result.range.Max - result.range.Min), 0, 1)
	end, { result.range.Min, result.range.Max })
	local callback6 = React.useCallback(function(x: number)
		return result.range.Min + x * (result.range.Max - result.range.Min)
	end, { result.range.Min, result.range.Max })
	local callback7 = React.useCallback(function(p: number)
		local result2 = callback6(p)
		return if result.step then calculateSliderStepValue(result2, result.step, result.range) else result2
	end, { callback6, result.step, result.range })

	local getBounds = React.useCallback(
		function()
			local result2 = callback5(bindable:getValue().Max)
			if result.step and result.step > 0 then
				local result3 = callback6(result2)
				local rounded = math.floor((result3 - result.range.Min) / result.step + 0.5)
				result2 = callback5(result.range.Min + rounded * result.step)
			end
			return 0, result2
		end,
		{
			bindable,
			callback5,
			result.step,
			callback6,
			result.range.Min,
		}
	)
	local getBounds2 = React.useCallback(
		function()
			local result2 = callback5(bindable:getValue().Min)
			if result.step and result.step > 0 then
				local result3 = callback6(result2)
				local rounded = math.floor((result3 - result.range.Min) / result.step + 0.5)
				result2 = callback5(result.range.Min + rounded * result.step)
			end
			return result2, 1
		end,
		{
			bindable,
			callback5,
			result.step,
			callback6,
			result.range.Min,
		}
	)
	local onSeek = React.useCallback(function(p: number)
		local value = bindable:getValue()
		callback3(NumberRange.new(math.min(callback7(p), value.Max), value.Max))
	end, { bindable, callback3, callback7 })
	local onSeek2 = React.useCallback(function(p: number)
		local value = bindable:getValue()
		callback3(NumberRange.new(value.Min, math.max(callback7(p), value.Min)))
	end, { bindable, callback3, callback7 })

	local callback8 = React.useCallback(function(value: number, flag: boolean)
		if flag then
			local bounds, max = getBounds2()
			onSeek2(math.clamp(value, bounds, max))
		else
			local bounds, max = getBounds()
			onSeek(math.clamp(value, bounds, max))
		end
	end, { getBounds2, getBounds, onSeek2, onSeek })

	local callback9 = React.useCallback(
		function(_, vector2: Vector2)
			if not isRange or lastInputMode == InputMode.Directional or not ref9.current then
				return
			end

			local sliderFraction = calculateSliderFraction(
				getGuiInputPosition(vector2, ref9.current),
				ref9.current,
				isVertical
			)
			local value = bindable:getValue()
			local result = callback5(value.Min)
			local result2 = callback5(value.Max)
			local current = math.abs(result2 - sliderFraction) < math.abs(sliderFraction - result)
				or result == result2 and sliderFraction > result2

			ref5.current = current
			if Flags.FoundationSliderCapture then
				setState4(current)
			end
			callback4(current)
			callback8(sliderFraction, current)
		end,
		{
			isRange,
			lastInputMode,
			isVertical,
			bindable,
			callback4,
			callback8,
			callback5,
		}
	)

	local callback10 = React.useCallback(function(_, vector2: Vector2)
		if not isRange or lastInputMode == InputMode.Directional or not ref9.current then
			return
		end

		local guiInputPosition = getGuiInputPosition(vector2, ref9.current)
		callback8(
			calculateSliderFraction(guiInputPosition, ref9.current, isVertical),
			ref5.current
		)
	end, { isRange, lastInputMode, isVertical, callback8 })

	local callback11 = React.useCallback(function()
		if not isRange then
			return
		end
		onDragEnded()
	end, { isRange, onDragEnded })

	local v3 = if Flags.FoundationSliderCapture
		then React.useCallback(function()
			setState3(false)
			GuiService.SelectedObject = ref2.current
		end, {})
		else nil

	local result2 = React.useMemo(
		function()
			return {
				getValue = function()
					if Flags.FoundationSliderCapture and isRange then
						local value = bindable:getValue()
						return if state4 then value.Max else value.Min
					end
					return mapped:getValue()
				end,
				onStep = if Flags.FoundationSliderCapture
					then function(p: number)
						if isRange then
							local value = bindable:getValue()
							if state4 then
								callback3(NumberRange.new(value.Min, math.max(p, value.Min)))
							else
								callback3(NumberRange.new(math.min(p, value.Max), value.Max))
							end
						else
							callback2(p)
						end
					end
					else function(p: number)
						local v
						if result.step then
							v = calculateSliderStepValue(p, result.step, result.range)
						else
							v = p
						end

						callback2(v)
					end,
				onExit = if Flags.FoundationSliderCapture then v3 else nil,
			}
		end,
		{
			mapped,
			callback2,
			result.step,
			result.range,
			if Flags.FoundationSliderCapture then isRange else nil,
			if Flags.FoundationSliderCapture then bindable else nil,
			if Flags.FoundationSliderCapture then state4 else nil,
			if Flags.FoundationSliderCapture then callback3 else nil,
			if Flags.FoundationSliderCapture then v3 else nil,
		}
	)

	local v4 = isSelected and not result.isDisabled
	local v5 = if Flags.FoundationSliderCapture then v4 and state3 else v4 and not isRange

	useSliderDirectionalInput(
		v5,
		result.step,
		result.range,
		isVertical,
		result2
	)

	local callback12 = React.useCallback(
		function(_, _: Vector2)
			local current = ref6.current
			if not current then
				return
			end

			local difference = result.range.Max - result.range.Min
			local current2 = if isVertical then -current.DragUDim2.Y.Scale else current.DragUDim2.X.Scale

			if lastInputMode == InputMode.Directional and math.abs(current2 - ref8.current) > 0.01 then
				ref7.current = (mapped:getValue() - result.range.Min) / difference - current2
				ref8.current = current2
				callback(ref7.current)
				return
			end

			ref8.current = current2

			local clamped = math.clamp(ref7.current + current2, 0, 1)
			local sum = result.range.Min + clamped * difference

			callback2(
				if result.step then calculateSliderStepValue(sum, result.step, result.range) else sum
			)
		end,
		{
			result.step,
			result.range,
			lastInputMode,
			mapped,
			callback2,
			isVertical,
			callback,
		}
	)

	local callback13 = React.useCallback(
		function(_, vector2: Vector2)
			setState2(true)

			if result.onDragStarted then
				result.onDragStarted()
			end

			ref8.current = 0

			local difference = result.range.Max - result.range.Min

			if lastInputMode == InputMode.Directional then
				ref7.current = (mapped:getValue() - result.range.Min) / difference
				callback(ref7.current)
				return
			end

			local v
			if ref9.current then
				v = result.range.Min + calculateSliderFraction(
					getGuiInputPosition(vector2, ref9.current),
					ref9.current,
					isVertical
				) * difference
			else
				v = result.range.Min
			end

			ref7.current = (v - result.range.Min) / difference

			callback2(
				if result.step then calculateSliderStepValue(v, result.step, result.range) else v
			)
			callback(ref7.current)
		end,
		{
			result.onDragStarted,
			result.step,
			result.range,
			lastInputMode,
			mapped,
			callback2,
			isVertical,
			callback,
		}
	)

	local callback14 = React.useCallback(function(_, _: Vector2)
		setState2(false)

		if result.onDragEnded then
			result.onDragEnded()
		end
	end, { result.onDragEnded })

	local onStateChanged = React.useCallback(function(p)
		setState(p)

		if Flags.FoundationSliderCapture then
			local isSelected = p == ControlState.Selected or p == ControlState.SelectedPressed
			if isRange and isSelected and not ref4.current then
				setState4(getSelectionEntryDirection(isVertical) < 0)
			end
			ref4.current = isSelected
		end
	end, { isRange, isVertical })

	local presentationContext = usePresentationContext()
	React.useEffect(function()
		local current = ref6.current
		if not current then
			return
		end
		current.ReferenceUIInstance = ref9.current
	end, {})

	local udim = if isVertical then UDim2.fromScale(0.5, 0) else UDim2.fromScale(1, 0.5)
	local anchorPoint = if result.isContained
		then mapped:map(function(value: number): Vector2
			local x = (value - result.range.Min) / (result.range.Max - result.range.Min)
			return if isVertical then Vector2.new(0.5, 1 - x) else Vector2.new(x, 0.5)
		end)
		else Vector2.new(0.5, 0.5)

	local udim_2 = UDim.new(0, getKnobSize(tokens, result.size).X.Offset)

	local udim_3
	if isVertical then
		udim_3 = UDim2.new(udim_2, result.width)
	else
		udim_3 = UDim2.new(result.width, udim_2)
	end

	local stroke = React.useMemo(function()
		local stroke = sliderVariants.knob.stroke
		if stroke == nil then
			return nil
		end
		return {
			Color = stroke.Color,
			Thickness = stroke.Thickness,
			Transparency = blendTransparencies(
				if typeof(stroke.Transparency) == "number" then stroke.Transparency else nil,
				if visible then 0 else 1
			),
		}
	end, { sliderVariants, visible })

	local state6, setState6 = React.useBinding(Vector2.zero)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState6(guiObject.AbsoluteSize)
	end, {})
	local knobAppearance = React.useMemo(
		function()
			return {
				size = result.size,
				style = if visible and state2 and not state5 then sliderVariants.knob.dragStyle else style,

				stroke = stroke,
				hasShadow = sliderVariants.knob.hasShadow,
			}
		end,
		{
			result.size,
			visible,
			state2,
			state5,
			sliderVariants.knob.dragStyle,
			style,
			stroke,
			sliderVariants.knob.hasShadow,
		}
	)
	local knobAppearance2 = React.useMemo(
		function()
			return {
				size = result.size,
				style = if visible and state2 and state5 then sliderVariants.knob.dragStyle else style,

				stroke = stroke,
				hasShadow = sliderVariants.knob.hasShadow,
			}
		end,
		{
			result.size,
			visible,
			state2,
			state5,
			sliderVariants.knob.dragStyle,
			style,
			stroke,
			sliderVariants.knob.hasShadow,
		}
	)

	local fraction = bindable:map(function(range: NumberRange)
		return callback5(range.Min)
	end)
	local bindableFraction = bindable:map(function(range: NumberRange)
		return callback5(range.Max)
	end)
	local v6 = isSelected and (not Flags.FoundationSliderCapture or state3)
	local fraction2
	if Flags.FoundationSliderCapture and isRange then
		fraction2 = if state4 then bindableFraction else fraction
	end

	local anchorPoint2 = if Flags.FoundationSliderCapture and isRange
		then (if result.isContained then fraction2:map(function(x: number)
			return if isVertical then Vector2.new(0.5, 1 - x) else Vector2.new(x, 0.5)
		end) else Vector2.new(0.5, 0.5))
		else nil

	local size = if Flags.FoundationSliderCapture and isRange
		then (if result.knob then state6:map(function(vector: Vector2)
			return UDim2.fromOffset(vector.X, vector.Y)
		end) else getKnobSize(tokens, result.size))
		else nil

	local onStateChanged2 = if Flags.FoundationSliderCapture then React.useCallback(function(_) end, {}) else nil

	local v7 = Flags.FoundationSliderCapture and lastInputMode == InputMode.Directional and isSelected

	local dragDetector
	if v7 then
		dragDetector = nil
	elseif isRange then
		dragDetector = React.createElement("UIDragDetector", {
			DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
			[React.Event.DragStart] = callback9,
			[React.Event.DragContinue] = callback10,
			[React.Event.DragEnd] = callback11,
			SelectionModeDragSpeed = UDim2.new(),
			Enabled = not result.isDisabled,
		})
	else
		dragDetector = React.createElement("UIDragDetector", {
			ref = ref6,
			ReferenceUIInstance = referenceUIInstance,
			DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
			DragAxis = if isVertical then Vector2.new(0, 1) else Vector2.new(1, 0),
			ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomScale,
			DragRelativity = Enum.UIDragDetectorDragRelativity.Absolute,
			MinDragTranslation = minDragTranslation,
			MaxDragTranslation = maxDragTranslation,
			[React.Event.DragStart] = callback13,
			[React.Event.DragContinue] = callback12,
			[React.Event.DragEnd] = callback14,
			SelectionModeDragSpeed = UDim2.new(),
			Enabled = not result.isDisabled,
		})
	end
	local children

	if isRange then
		children = {
			Fill = React.createElement(View, {
				tag = sliderVariants.fill.tag,
				AnchorPoint = Vector2.new(0, 0),
				Position = if isVertical
					then bindableFraction:map(function(value: number)
						return UDim2.fromScale(0, 1 - value)
					end)
					else fraction:map(function(xScale: number)
						return UDim2.fromScale(xScale, 0)
					end),
				Size = bindable:map(function(range: NumberRange): UDim2
					local difference = callback5(range.Max) - callback5(range.Min)
					return if isVertical then UDim2.fromScale(1, difference) else UDim2.fromScale(difference, 1)
				end),
				testId = `{result.testId}--fill`,
			}),
			MinKnob = React.createElement(SliderThumb, {
				trackRef = ref9,
				fraction = fraction,
				isVertical = isVertical,
				isDisabled = result.isDisabled,
				isDragEnabled = not v7,
				knobAppearance = knobAppearance,
				knob = result.knob,
				isContained = result.isContained,
				onSeek = onSeek,
				getBounds = getBounds,
				onDragStarted = onDragStarted,
				onDragEnded = onDragEnded,
				Visible = visible,
				onAbsoluteSizeChanged = if Flags.FoundationSliderCapture then onAbsoluteSizeChanged else nil,
				LayoutOrder = 1,
				testId = `{result.testId}--min`,
			}),
			MaxKnob = React.createElement(SliderThumb, {
				trackRef = ref9,
				fraction = bindableFraction,
				isVertical = isVertical,
				isDisabled = result.isDisabled,
				isDragEnabled = not v7,
				knobAppearance = knobAppearance2,
				knob = result.knob,
				isContained = result.isContained,
				onSeek = onSeek2,
				getBounds = getBounds2,
				onDragStarted = onDragStarted2,
				onDragEnded = onDragEnded,
				Visible = visible,
				onAbsoluteSizeChanged = if Flags.FoundationSliderCapture then onAbsoluteSizeChanged else nil,
				LayoutOrder = 2,
				testId = `{result.testId}--max`,
			}),
			SelectionCursor = if Flags.FoundationSliderCapture and v6
				then React.createElement(
					View,
					{
						Size = size,
						AnchorPoint = anchorPoint2,
						Position = fraction2:map(function(xScale: number): UDim2
							if isVertical then
								return UDim2.fromScale(0.5, 1 - xScale)
							end
							return UDim2.fromScale(xScale, 0.5)
						end),
						ZIndex = 3,
						selection = { Selectable = true },
						selectionGroup = selectionGroup,
						cursor = CursorType.Invisible,
						onStateChanged = onStateChanged2,
						ref = ref3,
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
	else
		children = {
			Fill = React.createElement(View, {
				tag = sliderVariants.fill.tag,
				AnchorPoint = if isVertical then Vector2.new(0, 1) else nil,
				Position = if isVertical then UDim2.fromScale(0, 1) else nil,
				Size = mapped:map(function(value: number): UDim2
					local ratio = (value - result.range.Min) / (result.range.Max - result.range.Min)
					return if isVertical then UDim2.fromScale(1, ratio) else UDim2.fromScale(ratio, 1)
				end),
				testId = `{result.testId}--fill`,
			}, {
				SelectionCursor = if v6
					then React.createElement(
						View,
						{
							Size = if result.knob
								then state6:map(function(vector: Vector2)
									return UDim2.fromOffset(vector.X, vector.Y)
								end)
								else getKnobSize(tokens, result.size),
							AnchorPoint = anchorPoint,
							Position = udim,
							selection = if Flags.FoundationSliderCapture then { Selectable = true } else nil,
							selectionGroup = if Flags.FoundationSliderCapture then selectionGroup else nil,

							cursor = if Flags.FoundationSliderCapture then CursorType.Invisible else nil,
							onStateChanged = onStateChanged2,
							ref = ref3,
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

				Knob = if result.knob
					then React.createElement(View, {
						tag = "size-0-0 auto-xy",
						AnchorPoint = anchorPoint,
						Position = udim,
						Visible = visible,
						onAbsoluteSizeChanged = onAbsoluteSizeChanged,
						testId = `{result.testId}--custom-knob`,
					}, result.knob)
					else React.createElement(PresentationContext.Provider, { value = value }, {
						Knob = React.createElement(Knob, {
							AnchorPoint = anchorPoint,
							Position = udim,
							size = result.size,
							style = style,
							stroke = stroke,
							hasShadow = sliderVariants.knob.hasShadow,
							testId = `{result.testId}--knob`,
						}),
					}),
			}),
		}
	end

	local udim_4
	if isVertical then
		udim_4 = UDim2.new(0, sliderVariants.bar.height, 1, 0)
	else
		udim_4 = UDim2.new(1, 0, 0, sliderVariants.bar.height)
	end

	local bar = React.createElement(View, {
		tag = sliderVariants.bar.tag,
		Size = udim_4,
		testId = `{result.testId}--bar`,
	}, children)
	local children2 = {
		DragDetector = dragDetector,
		Bar = bar,
	}

	if Flags.FoundationSliderCapture then
		return React.createElement(
			View,
			withCommonProps(result, {
				Size = udim_3,
				GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
				selectionGroup = if state3 then stops else escapes,
				ref = if isRange then ref9 else composedRef,
			}),
			{
				FocusTarget = React.createElement(
					View,
					{
						Size = UDim2.fromScale(1, 1),
						stateLayer = { affordance = StateLayerAffordance.None },
						cursor = if state3 then CursorType.Invisible else nil,
						onStateChanged = onStateChanged,
						isDisabled = result.isDisabled,
						ref = ref2,
						ZIndex = 0,
						testId = `{result.testId}--focus-target`,
					},
					{ DragDetector = dragDetector }
				),
				Bar = bar,
			}
		)
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = udim_3,
			GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
			stateLayer = { affordance = StateLayerAffordance.None },
			selectionGroup = if isRange then nil else sliderVariants.selectionGroup,
			cursor = CursorType.Invisible,
			onStateChanged = onStateChanged,
			isDisabled = result.isDisabled,
			ref = if isRange then ref9 else composedRef,
		}),
		children2
	)
end

return React.forwardRef(Slider)