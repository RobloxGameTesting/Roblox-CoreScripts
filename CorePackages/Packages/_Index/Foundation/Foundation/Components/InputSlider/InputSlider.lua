local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Components = Foundation.Components
local InputLabel = require(Components.InputLabel)
local Text = require(Components.Text)
local Types = require(Components.Types)
local View = require(Components.View)

local getStateLayerStyle = require(Components.Interactable.getStateLayerStyle)
local useSliderDirectionalInput = require(Components.InternalSlider.useSliderDirectionalInput)

local Flags = require(Foundation.Utility.Flags)
local devAssert = require(Foundation.Utility.devAssert)
local getBindableValue = require(Foundation.Utility.getBindableValue)
local mapBindable = require(Foundation.Utility.mapBindable)
local useLastInputMode = require(Foundation.Utility.Input.useLastInputMode)
local usePlugin = require(Foundation.Providers.Plugin.usePlugin)
local useStyleTags = require(Foundation.Providers.Style.useStyleTags)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ControlState = require(Foundation.Enums.ControlState)

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local InputMode = require(Foundation.Utility.Input.InputMode)

local OnChangeCallbackReason = require(Foundation.Enums.OnChangeCallbackReason)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local Tokens = require(Foundation.Providers.Style.Tokens)
local calculateInputSliderValue = require(script.Parent.calculateInputSliderValue)
local formatInputSliderValue = require(script.Parent.formatInputSliderValue)
local snapInputSliderValue = require(script.Parent.snapInputSliderValue)
local useInputSliderCapture = require(script.Parent.useInputSliderCapture)
local useInputSliderFill = require(script.Parent.useInputSliderFill)
local useInputSliderVariants = require(script.Parent.useInputSliderVariants)
local useTypedValueSteps = require(script.Parent.useTypedValueSteps)

local stops = {
	SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
	SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
	SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
	SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
}

local v = {
	sensitivity = 1,
	isDisabled = false,
	variant = if Flags.FoundationInputSliderVariant then InputVariant.Standard else nil,
	testId = "--foundation-input-slider",
}

local function ScrubDragDetector(props)
	if not props.isPresent then
		return nil
	end

	return React.createElement("UIDragDetector", {
		DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
		SelectionModeDragSpeed = UDim2.new(),
		Enabled = props.isEnabled,
		[React.Tag] = `data-testid={props.testId}`,
		[React.Event.DragStart] = props.onDragStart,
		[React.Event.DragContinue] = props.onDragContinue,
		[React.Event.DragEnd] = props.onDragEnd,
	})
end

local function isSelectedState(state): boolean -- 1 equivalent call inferred from this helper
	return state == ControlState.Selected or state == ControlState.SelectedPressed
end

local function isHoveredState(state): boolean -- 3 equivalent calls inferred from this helper
	return state == ControlState.Hover or state == ControlState.Pressed
end

local function isPointerOver(state, state2) -- 1 equivalent call inferred from this helper
	return isHoveredState(state) or isHoveredState(state2) -- inferred equivalent call
end

local function getFieldStateLayerStyle(tokens, state, isPresent: boolean) -- 1 equivalent call inferred from this helper
	if isPresent then
		return getStateLayerStyle(tokens, nil, ControlState.Pressed)
	elseif isHoveredState(state) then -- inferred equivalent call
		return getStateLayerStyle(tokens, nil, state)
	end
	return nil
end

local function resolveSensitivity(sensitivity: number): number -- 1 equivalent call inferred from this helper
	local flag = sensitivity > 0
	devAssert(flag, `InputSlider: sensitivity must be positive, got {sensitivity}.`)
	return if flag then sensitivity else 1
end

local function resolveStep(step: number?): number? -- 1 equivalent call inferred from this helper
	if step == nil then
		return nil
	end
	local flag = step > 0
	devAssert(flag, `InputSlider: step must be positive, got {step}.`)
	return if flag then step else nil
end

local function InputSlider(input, ref)
	local result = withDefaults(input, v)
	local tokens = useTokens()
	local Plugin = usePlugin()
	local lastInputMode = useLastInputMode()

	local range = result.range
	local step = resolveStep(result.step) -- inferred equivalent call
	local sensitivity = resolveSensitivity(result.sensitivity) -- inferred equivalent call
	local isDisabled = result.isDisabled

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)
	local ref5 = if Flags.FoundationSliderSharedCapture then nil else React.useRef(0)
	local ref6 = React.useRef(false)

	local state, setState = React.useState(false)
	local isPresent, setIsPresent = React.useState(false)
	local state2, setState2 = React.useState(false)
	local v2 = false
	local setState3
	if not Flags.FoundationSliderSharedCapture then
		v2, setState3 = React.useState(false)
	end
	local state3, onStateChanged = React.useState(ControlState.Initialize)
	local state4, onStateChanged2 = React.useState(ControlState.Initialize)
	local state5, setState4 = React.useBinding("")

	local selectedState = if Flags.FoundationSliderSharedCapture then nil else isSelectedState(state3) -- inferred equivalent call

	local getValue = React.useCallback(function()
		return math.clamp(getBindableValue(result.value), range.Min, range.Max)
	end, { result.value, range })

	local changeValue = React.useCallback(function(p: number, p2)
		if p ~= getValue() then
			result.onValueChanged(p, p2)
		end
	end, { result.onValueChanged, getValue })

	local callback = React.useCallback(function()
		local current = ref2.current
		if current == nil or isDisabled then
			return
		end

		current:CaptureFocus()

		task.defer(function()
			if current.Parent ~= nil and current:IsFocused() then
				current.SelectionStart = 1
				current.CursorPosition = utf8.len(current.Text) + 1
			end
		end)
	end, { isDisabled })

	local onDragStart = React.useCallback(function(_, vector2: Vector2)
		if isDisabled then
			return
		end
		setState2(true)
		ref3.current = {
			pressX = vector2.X,
			originX = vector2.X,
			startValue = getValue(),
			hasStarted = false,
		}
	end, { isDisabled, getValue })

	local onDragContinue = React.useCallback(function(_, vector2: Vector2)
		local current = ref3.current
		if current == nil then
			return
		end

		if not current.hasStarted then
			if math.abs(vector2.X - current.pressX) < 3 then
				return
			end
			current.hasStarted = true
			current.originX = vector2.X

			ref6.current = false
			setIsPresent(true)
			if result.onDragStarted then
				result.onDragStarted()
			end
		end

		changeValue(
			calculateInputSliderValue(
				current.startValue,
				vector2.X - current.originX,
				sensitivity * 0.25,
				step,
				range
			),
			OnChangeCallbackReason.Drag
		)
	end, { result.onDragStarted, changeValue, sensitivity, step, range })

	local onDragEnd = React.useCallback(function()
		setState2(false)
		local current = ref3.current
		ref3.current = nil
		if current == nil then
			return
		end

		if current.hasStarted then
			setIsPresent(false)
			if result.onDragEnded then
				result.onDragEnded()
			end
		else
			callback()
		end
	end, { result.onDragEnded, callback })

	local ref7 = React.useRef(result.onDragEnded)
	ref7.current = result.onDragEnded

	local callback2 = React.useCallback(function()
		local current = ref3.current
		ref3.current = nil
		if current == nil or not current.hasStarted then
			return
		end

		setIsPresent(false)
		if ref7.current then
			ref7.current()
		end
	end, {})

	React.useEffect(function()
		return function()
			local current = ref3.current

			ref3.current = nil
			if current ~= nil and current.hasStarted and ref7.current then
				ref7.current()
			end
		end
	end, {})

	local callback3 = React.useCallback(function(guiObject)
		local text = formatInputSliderValue(getValue())
		ref4.current = false
		setState4(text)
		guiObject.Text = text
		setState(true)
	end, { getValue })

	local callback4 = React.useCallback(
		function(guiObject, flag: boolean, input)
			setState(false)

			local isEscape = input ~= nil and input.KeyCode == Enum.KeyCode.Escape

			if ref4.current or isEscape then
				ref4.current = false
				return
			end

			local number = tonumber(guiObject.Text)

			local flag2 = number ~= number
			if number == nil or flag2 or guiObject.Text == formatInputSliderValue(getValue()) then
				return
			end

			local result = snapInputSliderValue(number, step, range)

			if result ~= getValue() then
				ref6.current = true
			end
			changeValue(
				result,
				if flag then OnChangeCallbackReason.Keyboard else OnChangeCallbackReason.FocusLost
			)
		end,
		{ getValue, changeValue, range, step }
	)

	local callback5 = React.useCallback(function(guiObject)
		setState4(guiObject.Text)
	end, {})

	local callback6 = React.useCallback(function()
		local current = ref2.current
		if current and current:IsFocused() then
			ref4.current = true
			current:ReleaseFocus()
		end
	end, {})

	if Flags.FoundationInputSliderTypedValueSteps then
		useTypedValueSteps({
			isTyping = state,
			isDisabled = isDisabled,
			textBoxRef = ref2,
			step = step,
			defaultStep = 1,
			range = range,
			getValue = getValue,
			changeValue = changeValue,
		})
	end

	local inputSliderCapture
	if Flags.FoundationSliderSharedCapture then
		inputSliderCapture = useInputSliderCapture({
			getValue = getValue,
			changeValue = changeValue,
			range = range,
			step = step,
			isDisabled = isDisabled,
			isFocused = state,
			lastInputMode = lastInputMode,
		})
	end

	if Flags.FoundationSliderSharedCapture then
		v2 = inputSliderCapture.isCaptured
	end

	local v3 = state or isPresent or v2
	local fn = if Flags.FoundationSliderSharedCapture
		then inputSliderCapture.startCapture
		else React.useCallback(function()
			ref5.current = getValue()
			setState3(true)
		end, { getValue })

	local fn2 = if Flags.FoundationSliderSharedCapture
		then inputSliderCapture.commitCapture
		else React.useCallback(function()
			setState3(false)
		end, {})

	local onExit = if Flags.FoundationSliderSharedCapture
		then nil
		else React.useCallback(function()
			changeValue(ref5.current, OnChangeCallbackReason.Keyboard)
			setState3(false)
		end, { changeValue })

	local v4 = if Flags.FoundationSliderSharedCapture
		then nil
		else React.useMemo(function()
			return {
				getValue = getValue,
				onStep = function(dt: number)
					if step == nil then
						local value = getValue()
						local sign = math.sign(dt - value)
						dt = math.clamp(value + sign * 1, range.Min, range.Max)
					end
					changeValue(dt, OnChangeCallbackReason.Keyboard)
				end,
				onExit = onExit,
			}
		end, { getValue, changeValue, onExit, step, range })

	if not Flags.FoundationSliderSharedCapture then
		useSliderDirectionalInput(
			v2 and not isDisabled,
			step or 1,
			range,
			false,
			v4
		)

		React.useEffect(function()
			local flag = lastInputMode ~= nil and lastInputMode ~= InputMode.Directional
			if v2 and (not selectedState or state or flag) then
				setState3(false)
			end
		end, { v2, selectedState, state, lastInputMode })
	end

	local onActivated = React.useCallback(function(_, input)
		local isReturn = input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter
		if not isReturn and input.KeyCode ~= Enum.KeyCode.ButtonA then
			return
		end

		if v2 then
			fn2()
		elseif isReturn then
			callback()
		else
			fn()
		end
	end, { v2, fn2, callback, fn })

	React.useEffect(function()
		if isDisabled then
			if not Flags.FoundationSliderSharedCapture then
				setState3(false)
			end
			callback6()
			callback2()
		end
	end, { isDisabled, callback2 })

	local v5 = not isDisabled and not state and (isPresent or isPointerOver(state3, state4)) -- inferred equivalent call

	React.useEffect(function()
		if Plugin == nil or not v5 then
			return
		end

		local mouse = Plugin:GetMouse()
		local icon = mouse.Icon
		mouse.Icon = "rbxasset://SystemCursors/SizeEW"
		return function()
			mouse.Icon = icon
		end
	end, { Plugin, v5 })

	local inputSliderVariants = useInputSliderVariants(
		tokens,
		v3,
		isDisabled,
		result.variant,
		v5 or v2
	)
	local inputSliderFill = useInputSliderFill(
		result.value,
		range,
		inputSliderVariants.fill.filledStyle,
		inputSliderVariants.fill.unfilledStyle,
		ref6
	)

	local text = React.useMemo(function()
		if state then
			return state5
		end
		return mapBindable(result.value, function(value: number)
			return formatInputSliderValue(math.clamp(value, range.Min, range.Max))
		end)
	end, { state, state5, result.value, range })

	local isUtility = Flags.FoundationInputSliderVariant and result.variant == InputVariant.Utility
	local fieldStateLayerStyle
	if isDisabled or state or v2 or isUtility then
		fieldStateLayerStyle = nil
	else
		fieldStateLayerStyle = getFieldStateLayerStyle(tokens, state3, isPresent) -- inferred equivalent call
	end

	local styleTags = useStyleTags(inputSliderVariants.textBox.tag)

	local v6 = {
		isPresent = isPresent or state2 or lastInputMode ~= InputMode.Directional,
		isEnabled = not state and (not isDisabled or state2),
		onDragStart = onDragStart,
		onDragContinue = onDragContinue,
		onDragEnd = onDragEnd,
	}

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = UDim2.new(result.width or UDim.new(1, 0), UDim.new()),
			tag = inputSliderVariants.container.tag,
			selectionGroup = if v2 then stops else nil,
			ref = ref,
		}),
		{
			Label = if result.label and result.label ~= ""
				then React.createElement(View, {
					tag = "auto-xy",
					onStateChanged = onStateChanged2,
					stateLayer = { affordance = StateLayerAffordance.None },
					selection = { Selectable = false },
					isDisabled = isDisabled,
					LayoutOrder = 1,
					testId = `{result.testId}--label`,
				}, {
					Text = React.createElement(InputLabel, {
						Text = result.label,
						size = InputLabelSize.XSmall,
						isDisabled = isDisabled,
						testId = `{result.testId}--label-text`,
					}),
					DragDetector = React.createElement(
						ScrubDragDetector,
						Dash.join(v6, { testId = `{result.testId}--label--drag-detector` })
					),
				})
				else nil,

			Field = React.createElement(View, {
				tag = inputSliderVariants.field.tag,
				stateLayer = { affordance = StateLayerAffordance.None },
				backgroundStyle = inputSliderVariants.field.backgroundStyle,
				cursor = inputSliderVariants.field.cursor,
				onStateChanged = onStateChanged,
				onActivated = onActivated,
				isDisabled = isDisabled,
				ref = if Flags.FoundationSliderSharedCapture then inputSliderCapture.fieldRef else nil,
				LayoutOrder = 2,
				testId = `{result.testId}--field`,
			}, {
				Fill = React.createElement("UIGradient", {
					Color = inputSliderFill.color,
					Transparency = inputSliderFill.transparency,
					Offset = inputSliderFill.offset,
					[React.Tag] = `data-testid={result.testId}--fill`,
				}),
				DragDetector = React.createElement(
					ScrubDragDetector,
					Dash.join(v6, { testId = `{result.testId}--field--drag-detector` })
				),
				StateLayer = if fieldStateLayerStyle
					then React.createElement(View, {
						tag = "size-full radius-small",
						backgroundStyle = fieldStateLayerStyle,
						ZIndex = 2,
						testId = `{result.testId}--state-layer`,
					})
					else nil,

				Content = React.createElement(
					View,
					{ tag = "row align-y-center gap-xxsmall size-full padding-x-small", ZIndex = 3 },
					{
						Value = React.createElement("TextBox", {
							Text = text,
							ClearTextOnFocus = false,
							TextEditable = not isDisabled,
							Interactable = state,
							Selectable = false,
							AutomaticSize = Enum.AutomaticSize.X,
							Size = UDim2.fromScale(0, 1),
							TextColor3 = inputSliderVariants.textBox.TextColor3,
							TextTransparency = inputSliderVariants.textBox.TextTransparency,
							LayoutOrder = 1,
							ref = ref2,
							[React.Tag] = `{styleTags} data-testid={result.testId}--textbox`,
							[React.Event.Focused] = callback3,
							[React.Event.FocusLost] = callback4,
							[React.Change.Text] = callback5,
						}),
						Suffix = if result.suffix
							then React.createElement(Text, {
								Text = result.suffix,
								tag = inputSliderVariants.suffix.tag,
								textStyle = inputSliderVariants.suffix.textStyle,
								LayoutOrder = 2,
								testId = `{result.testId}--suffix`,
							})
							else nil,
					}
				),
			}),
		}
	)
end

return React.memo(React.forwardRef(InputSlider))