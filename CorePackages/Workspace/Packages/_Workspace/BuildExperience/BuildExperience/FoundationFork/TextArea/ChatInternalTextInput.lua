local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local components = foundation.Components
local Icon = require(components.Icon)
local Padding = require(components.Padding)
local normalizeFontFace = require(foundation.Utility.normalizeFontFace)
local ScrollView = require(components.ScrollView)
local Types = require(components.Types)
local View = require(components.View)

local Constants = require(foundation.Constants)
local blendTransparencies = require(foundation.Utility.blendTransparencies)
local getBindableValue = require(foundation.Utility.getBindableValue)
local getDisabledStyle = require(foundation.Utility.getDisabledStyle)
local getMultiLineTextHeight = require(foundation.Utility.getMultiLineTextHeight)
local isPluginSecurity = require(foundation.Utility.isPluginSecurity)
local mapBindable = require(foundation.Utility.mapBindable)
local truncateTextToCursor = require(foundation.Components.InternalTextInput.truncateTextToCursor)
local chatTextAreaDebug = require(script.Parent.chatTextAreaDebug)
local measureTextLineCount = require(script.Parent.measureTextLineCount)
local useComposerFocusLock = require(script.Parent.useComposerFocusLock)
local useComposerKeyboardConnections = require(script.Parent.useComposerKeyboardConnections)

local useBindable = require(foundation.Utility.useBindable)
local usePreferredInput = require(foundation.Utility.usePreferredInput)
local useStyleTags = require(foundation.Providers.Style.useStyleTags)
local useTextInputVariants = require(components.TextInput.useTextInputVariants)
local useTokens = require(foundation.Providers.Style.useTokens)
local withCommonProps = require(foundation.Utility.withCommonProps)
local withDefaults = require(foundation.Utility.withDefaults)

local InputFocusBehavior = require(foundation.Enums.InputFocusBehavior)

local InputSize = require(foundation.Enums.InputSize)

local InputVariant = require(foundation.Enums.InputVariant)

local Radius = require(foundation.Enums.Radius)

local ControlState = require(foundation.Enums.ControlState)
local StateLayerAffordance = require(foundation.Enums.StateLayerAffordance)

local v = {
	size = InputSize.Large,
	variant = InputVariant.Standard,
	numLines = 1,
	testId = "--foundation-internal-text-input",
	Selectable = true,
}

local memo = React.memo(React.forwardRef(function(props, ref)
	local isBoundsChecker = props.isBoundsChecker
	local isMultiLine = props.isMultiLine or isBoundsChecker

	return React.createElement(
		"TextBox",
		{
			ClearTextOnFocus = false,
			Selectable = false,
			Active = if isBoundsChecker then false else nil,
			Visible = if isBoundsChecker then false else nil,
			FontFace = normalizeFontFace(props.fontStyle.Font),
			TextSize = props.fontStyle.FontSize,
			LineHeight = props.fontStyle.LineHeight,
			TextColor3 = if props.textStyle then props.textStyle.Color3 else nil,
			TextTransparency = if props.textStyle then props.textStyle.Transparency else nil,
			MultiLine = isMultiLine,
			TextWrapped = isMultiLine,
			TextYAlignment = if isMultiLine then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
			TextEditable = not isBoundsChecker and not props.isDisabled,
			PlaceholderText = props.placeholder,
			TextInputType = if isPluginSecurity() then props.textInputType else nil,
			ManualFocusRelease = if props.manualFocusRelease then true else nil,
			ShouldEmitReturnEvents = if props.shouldEmitReturnEvents then true else nil,
			OverlayNativeInput = if props.overlayNativeInput then true else nil,
			Size = if props.Size ~= nil then props.Size else UDim2.fromScale(1, 1),
			AutomaticSize = props.automaticSize,
			Text = if isBoundsChecker then nil elseif typeof(props.text) == "string" then props.text else props.text,
			ref = ref,
			[React.Tag] = props.tag,
			[React.Change.Text] = props.onTextChanged,
			[React.Change.CursorPosition] = props.onCursorPositionChanged,
			[React.Event.Focused] = props.onFocusGained,
			[React.Event.FocusLost] = props.onFocusLost,
			[React.Event.InputChanged] = props.onInputChanged,
			[React.Event.InputEnded] = props.onInputEnded,
		},
		if props.padding then {
			Padding = React.createElement(Padding, { value = props.padding }),
		} else nil,
		props.children
	)
end))

local function InternalTextInput(props, p)
	local currentProps = props
	if props.Selectable == nil then
		currentProps = table.clone(props)
		currentProps.Selectable = true
	end

	local result = withDefaults(currentProps, v)
	local tokens = useTokens()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef("")
	local ref6 = React.useRef(getBindableValue(result.text))

	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(Vector2.zero)
	local ref9 = React.useRef(false)
	local ref10 = React.useRef(0)
	local hover, setHover = React.useState(false)
	local state, setState = React.useState(false)

	local textInputVariants = useTextInputVariants(
		tokens, result.size, result.variant, result.radius, state, result.hasError
	)
	local container = textInputVariants.container
	local small
	if result.leadingElement ~= nil then
		small = tokens.Gap.Small
	elseif result.trailingElement ~= nil then
		small = tokens.Gap.XSmall
	end

	local tag
	if small == nil and result.trailingElement and typeof(container.tag) == "string" then
		tag = string.gsub(container.tag, "gap%-large", "gap-xsmall")
	else
		tag = container.tag
	end

	local v2
	if state and result.variant == InputVariant.Standard and not result.hasError then
		v2 = tokens.Color.Stroke.Default
	else
		v2 = container.strokeStyle
	end
	local styleTags = useStyleTags(textInputVariants.textBox.tag)

	local isDisabled = result.isDisabled
	local isDisabled2 = result.isDisabled and result.trailingElement == nil

	local preferredInput = usePreferredInput()
	local state2, setState2 = React.useState(false)
	local isTouch = preferredInput == Enum.PreferredInput.Touch

	local standard = tokens.Stroke.Standard
	local v3 = math.ceil(standard) * 2
	local thick = tokens.Stroke.Thick
	local v4 = math.ceil(thick) * 2

	useComposerFocusLock(isDisabled == true, { ref, ref2 })

	local disabledStyle = getDisabledStyle(tokens.Color.Content.Emphasis, isDisabled)
	local fontStyle = textInputVariants.textBox.fontStyle
	local fontSize = fontStyle.FontSize
	local lineHeight = fontStyle.LineHeight

	local multiLineTextHeight = getMultiLineTextHeight(fontSize, 1, lineHeight)
	local state3, setState3 = React.useState(1)
	local state4, setState4 = React.useState(multiLineTextHeight)
	local hasMaxLines = result.maxLines ~= nil
	local state5, setState5 = React.useState(function()
		return getBindableValue(result.text)
	end)

	React.useEffect(function()
		chatTextAreaDebug.setEnabled(result.composerDebug == true)
		return function() end
	end, { result.composerDebug })

	local callback = React.useCallback(function()
		local current = ref.current or ref2.current
		if current and current.AbsoluteSize.X > 0 then
			return current.AbsoluteSize.X
		end
		local refCurrent = ref4.current
		if refCurrent and refCurrent.AbsoluteWindowSize.X > 0 then
			return refCurrent.AbsoluteWindowSize.X
		end
		return 0
	end, {})

	local callback2 = React.useCallback(
		function(text: string)
			local textLineCount = measureTextLineCount({
				text = text,
				maxLines = result.maxLines,
				singleLineHeight = multiLineTextHeight,
				layoutWidth = callback(),
				font = normalizeFontFace(fontStyle.Font),
				fontSize = fontSize,
			})
			local v
			if textLineCount.boundsY and textLineCount.boundsY > 0 then
				v = math.ceil(textLineCount.boundsY)
			else
				v = multiLineTextHeight
			end

			setState4(math.max(v, textLineCount.lineCount * multiLineTextHeight))
			return textLineCount.lineCount
		end,
		{
			fontSize,
			lineHeight,
			fontStyle.Font,
			result.maxLines,
			callback,
			multiLineTextHeight,
		}
	)

	local text = if hasMaxLines then result.text else getBindableValue(result.text)

	local v5 = if result.maxLines then state3 else math.max(1, result.numLines)
	local isMultiLine = if result.alwaysMultiLine then true else v5 > 1

	React.useEffect(function()
		if not hasMaxLines then
			return function() end
		end
		local bindableValue = getBindableValue(result.text)
		setState5(bindableValue)
		setState3(callback2(bindableValue))
		task.defer(function()
			setState3(callback2(bindableValue))
		end)

		if typeof(result.text) == "table" and result.text.getValue ~= nil then
			return React.__subscribeToBinding(result.text, function(current: string)
				if current == ref6.current then
					return
				end

				chatTextAreaDebug.log("syncFromParent", `len={utf8.len(current) or #current}`)
				ref6.current = current
				setState5(current)
				setState3(callback2(current))
				task.defer(function()
					setState3(callback2(current))
				end)
			end)
		end
		return function() end
	end, { result.text, callback2, hasMaxLines })

	local setSelectionStart = React.useCallback(function(selectionStart)
		if ref.current then
			ref.current.SelectionStart = selectionStart
		end
		if ref2.current then
			ref2.current.SelectionStart = selectionStart
		end
	end, {})

	local setCursorPosition = React.useCallback(function(cursorPosition)
		if ref.current then
			ref.current.CursorPosition = cursorPosition
		end
		if ref2.current then
			ref2.current.CursorPosition = cursorPosition
		end
	end, {})

	local callback3 = React.useCallback(function()
		local current = ref.current or ref2.current
		if current == nil or current.Parent == nil then
			return
		end

		local result = utf8.len(current.Text)
		if result then
			setSelectionStart(0)
			setCursorPosition(result + 1)
		end
	end, { setSelectionStart, setCursorPosition })

	local focus = React.useCallback(
		function()
			if ref.current == nil then
				return
			end

			ref.current:CaptureFocus()
			if result.focusBehavior == InputFocusBehavior.Highlight then
				task.spawn(callback3)
			end
		end,
		{
			callback3,
			result.focusBehavior,
		}
	)

	local releaseFocus = React.useCallback(function()
		if ref.current then
			ref.current:ReleaseFocus()
		end
		if ref2.current then
			ref2.current:ReleaseFocus()
		end
		setState2(false)
		setState(false)
	end, {})

	local getIsFocused = React.useCallback(function()
		if ref.current then
			return (ref.current:IsFocused())
		end
		return nil
	end, {})

	local getSelectionStart = React.useCallback(function()
		if ref.current then
			return ref.current.SelectionStart
		end
		return nil
	end, {})

	local getCursorPosition = React.useCallback(function()
		if ref.current then
			return ref.current.CursorPosition
		end
		return nil
	end, {})

	local onActivated = React.useCallback(function()
		if ref.current then
			ref.current.Text = ""
		end
	end, {})

	React.useImperativeHandle(
		p,
		function()
			return {
				getIsFocused = getIsFocused,
				focus = focus,
				releaseFocus = releaseFocus,
				setHover = setHover,
				getSelectionStart = getSelectionStart,
				getCursorPosition = getCursorPosition,
				setCursorPosition = setCursorPosition,
				setSelectionStart = setSelectionStart,
			}
		end,
		{
			getCursorPosition,
			getIsFocused,
			getSelectionStart,
			focus,
			releaseFocus,
			setCursorPosition,
			setSelectionStart,
		}
	)

	local onTextChanged = React.useCallback(
		function(guiObject)
			if guiObject == nil or guiObject.Parent == nil or ref5.current ~= "" then
				return
			end

			local text = guiObject.Text
			if ref9.current and text ~= "" then
				return
			end

			if text == ref6.current then
				return
			end
			ref6.current = text

			if isMultiLine and ref3.current then
				ref3.current.Text = text
			end

			if hasMaxLines then
				setState5(text)
			end

			if result.maxLines then
				setState3(callback2(text))
				task.defer(function()
					setState3(callback2(text))
				end)
			end

			result.onChanged(text)
		end,
		{ result.onChanged, isMultiLine, state2, result.maxLines, callback2, hasMaxLines }
	)

	local ref11 = React.useRef(false)

	local onInputChanged = React.useCallback(function(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			ref11.current = false
		end
	end, {})

	local callback4 = React.useCallback(function(_, input)
		if not ref11.current then
			return
		end

		ref11.current = false

		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		callback3()
	end, {
		setSelectionStart,
		setCursorPosition,
		callback3,
	})

	local callback5 = React.useCallback(function(current: string)
		ref6.current = current
		if hasMaxLines then
			setState5(current)
		end
		if result.maxLines then
			setState3(callback2(current))
		end
		result.onChanged(current)
	end, { result.maxLines, callback2, result.onChanged, hasMaxLines })

	local flag = result.onReturnPressed ~= nil and not isTouch

	local callback6 = React.useCallback(function(_, p: string)
		if result.onReturnPressed == nil then
			return
		end

		local now = os.clock()
		if now - ref10.current < 0.15 then
			chatTextAreaDebug.log("returnSubmit", `source={p} skipped=debounced`)
			return
		end

		chatTextAreaDebug.log("returnSubmit", `source={p}`)
		ref10.current = now
		ref9.current = true
		result.onReturnPressed()

		task.delay(0.15, function()
			ref9.current = false
		end)
	end, { result.onReturnPressed })

	local onReturnPressed = React.useCallback(function(_: boolean, flag: boolean)
		local current = ref.current
		if current == nil or current:IsFocused() ~= true then
			return
		end

		if flag then
			local text = current.Text
			task.defer(function()
				if current.Parent == nil then
					return
				end

				local currentText = current.Text
				if currentText ~= text then
					chatTextAreaDebug.log(
						"returnNewline",
						"source=UserInputService.InputBegan-shift engineInserted=true"
					)
					callback5(currentText)
				end
			end)
			return
		end

		callback6(current, "UserInputService.InputBegan")
	end, { callback6, callback5 })

	local composerKeyboardConnections = useComposerKeyboardConnections({
		enabled = flag == true,
		onReturnPressed = onReturnPressed,
	})

	local connect = composerKeyboardConnections.connect
	local disconnect = composerKeyboardConnections.disconnect

	local onFocusGained = React.useCallback(
		function()
			if isDisabled then
				return
			end

			if isMultiLine and isTouch then
				if ref.current and ref.current.Parent then
					ref5.current = ref.current.Text
				end
				setState2(true)
			end

			setState(true)
			if result.onFocus then
				result.onFocus()
			end

			if flag then
				connect()
			end

			local focusBehavior = result.focusBehavior
			if focusBehavior == InputFocusBehavior.Clear then
				ref5.current = ""
				if ref.current then
					ref.current.Text = ""
				end
				if ref2.current then
					ref2.current.Text = ""
				end
			elseif focusBehavior == InputFocusBehavior.Highlight then
				ref11.current = true
			end
		end,
		{
			result.onFocus,
			isDisabled,
			isTouch,
			isMultiLine,
			result.focusBehavior,
			flag,
			connect,
		}
	)

	local onInputEnded = React.useCallback(function(a, b)
		callback4(a, b)
	end, { callback4 })

	local callback7 = React.useCallback(
		function(p, flag2: boolean, p2)
			chatTextAreaDebug.log("textBox.FocusLost", `enterPressed={flag2}`)

			if flag then
				disconnect()
			end

			setState(false)
			ref11.current = false

			if isMultiLine then
				setState2(false)
			end

			if result.onFocusLost then
				result.onFocusLost(p2)
			end

			if flag2 and flag then
				callback6(p, "TextBox.FocusLost")
			end
		end,
		{
			isMultiLine,
			result.onFocusLost,
			flag,
			callback6,
			disconnect,
		}
	)

	local onStateChanged = React.useCallback(function(p)
		setHover(p == ControlState.Hover)
	end, {})

	local callback8 = React.useCallback(function(p, current: Vector2)
		ref7.current = current
		if result.onDragStarted then
			result.onDragStarted(p, current)
		end
	end, { result.onDragStarted })

	local callback9 = React.useCallback(function(p, vector2: Vector2)
		if result.onDrag then
			result.onDrag(p, vector2)
		end
	end, { result.onDrag })

	local callback10 = React.useCallback(function(p, current: Vector2)
		if ref7.current == current then
			focus()
		else
			releaseFocus()
			setState(false)
		end
		ref7.current = nil
		if result.onDragEnded then
			result.onDragEnded(p, current)
		end
	end, { result.onDragEnded, focus, releaseFocus })

	local multiLineTextHeight2 =
		if result.maxLines then getMultiLineTextHeight(fontSize, result.maxLines, lineHeight) else nil

	local result2 = React.useMemo(
		function()
			if result.maxLines then
				return math.clamp(
					math.max(multiLineTextHeight, state4),
					multiLineTextHeight,
					multiLineTextHeight2
				)
			end

			return getMultiLineTextHeight(fontSize, v5, lineHeight)
		end,
		{
			result.maxLines,
			multiLineTextHeight,
			state4,
			multiLineTextHeight2,
			fontSize,
			v5,
			lineHeight,
		}
	)

	local udim = React.useMemo(function(): UDim
		local multiLineTextHeight = getMultiLineTextHeight(fontSize, 1, lineHeight)
		local v = math.round((container.minHeight - v3 - multiLineTextHeight) * 2) / 2

		local sum = multiLineTextHeight + math.round(v) + v3
		return UDim.new(0, math.ceil(sum / 2))
	end, { container.minHeight, v3, fontSize, lineHeight })

	local result3 = React.useMemo(function()
		if result.maxLines then
			return udim
		end
		if result.radius == Radius.Circle then
			return UDim.new(0, math.ceil(container.minHeight / 2))
		end
		return nil
	end, { result.maxLines, udim, container.minHeight, result.radius })

	local cursor = React.useMemo(function()
		return {
			radius = result3 or UDim.new(0, container.radius),
			offset = tokens.Stroke.Thick,
			borderWidth = tokens.Stroke.Thick,
		}
	end, { tokens, container.radius, result3 })

	local v6, yOffset = React.useMemo(
		function()
			local v = math.round((container.minHeight - v3 - getMultiLineTextHeight(fontSize, 1, lineHeight)) * 2) / 2

			local udim = UDim.new(0, math.floor(v / 2))
			local udim_2 = UDim.new(0, math.ceil(v / 2))
			local sum = result2 + math.round(v) + v3

			return {
				top = udim,
				bottom = udim_2,
				left = UDim.new(0, 0),
				right = UDim.new(0, 0),
			}, sum
		end,
		{
			container.minHeight,
			v3,
			v4,
			fontSize,
			result2,
			lineHeight,
		}
	)

	local yOffset2 = v6.bottom.Offset + v6.top.Offset
	local textPaddingOnParent = result.textPaddingOnParent == true
	local padding = if textPaddingOnParent then nil else v6
	local yOffset3 = if textPaddingOnParent then result2 else result2 + yOffset2
	local v7 = isMultiLine and result.maxLines ~= nil and not state2

	local v8 = if textPaddingOnParent then state4 else state4 + yOffset2

	local yOffset4 = if v7 then math.max(yOffset3, v8) else yOffset3

	local yOffset5 = if textPaddingOnParent then yOffset4 + yOffset2 else yOffset4

	local udim_2 = UDim2.new(1, 0, 0, yOffset4)
	local udim_3 = UDim2.new(1, 0, 0, yOffset3)

	React.useEffect(function()
		if result.maxLines then
			chatTextAreaDebug.log("layout", `lineCount={v5} borderFrameHeight={yOffset}`)
		end
		return function() end
	end, { v5, yOffset, result.maxLines })

	local layout = React.useMemo(function()
		if isMultiLine then
			return {
				FillDirection = Enum.FillDirection.Vertical,
				ItemLineAlignment =
					if result.maxLines ~= nil then Enum.ItemLineAlignment.Start else Enum.ItemLineAlignment.Center,
			}
		end
		return nil
	end, { isMultiLine, result.maxLines })

	local scroll = React.useMemo(function()
		if isMultiLine then
			return {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromOffset(0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				VerticalScrollBarInset = Enum.ScrollBarInset.Always,
			}
		end
		return nil
	end, { isMultiLine })

	local callback11 = React.useCallback(function(p)
		local current = ref4.current
		local refCurrent = ref3.current
		if current == nil or refCurrent == nil then
			return
		end

		local product = p.TextSize * p.LineHeight
		local y = current.CanvasPosition.Y

		refCurrent.Text = truncateTextToCursor(p)
		local y2 = refCurrent.TextBounds.Y

		local sum = y - v6.top.Offset + v6.bottom.Offset

		local y3 = y + current.AbsoluteSize.Y - v6.top.Offset - v6.bottom.Offset

		if sum > y2 - product then
			current.CanvasPosition += Vector2.new(0, y2 - product - sum)
		end

		if y2 > y3 then
			current.CanvasPosition += Vector2.new(0, y2 - y3)
		end
	end, { v6 })

	local callback12 = React.useCallback(function(current)
		if current == nil then
			return
		end

		ref4.current = current
		current.ClipsDescendants = true
		current.CanvasPosition = ref8.current
	end, {})

	local callback13 = React.useCallback(function(textBox)
		if textBox then
			textBox.Text = ref5.current
			ref5.current = ""
			task.delay(0, function()
				if textBox.Parent ~= nil then
					textBox:CaptureFocus()
				end
			end)
		end
	end, {})

	local callback14 = React.useCallback(function(scrollingFrame)
		ref8.current = scrollingFrame.CanvasPosition
	end, {})

	local dragDetector = React.useMemo(
		function()
			if not result.onDragStarted and not result.onDrag and not result.onDragEnded then
				return nil
			end

			return React.createElement("UIDragDetector", {
				DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
				[React.Event.DragStart] = callback8,
				[React.Event.DragContinue] = callback9,
				[React.Event.DragEnd] = callback10,
				Enabled = not state and not isDisabled,
			})
		end,
		{
			callback8,
			callback9,
			callback10,
			state,
			isDisabled,
			result.onDragStarted,
			result.onDrag,
			result.onDragEnded,
		}
	)

	local bindable = useBindable(if result.horizontalPadding then result.horizontalPadding.left or UDim.new(0, 0) else UDim.new(0, 0))

	local bindable2 = useBindable(if result.horizontalPadding then result.horizontalPadding.right or UDim.new(0, 0) else UDim.new(0, 0))

	local udim_4 = React.useMemo(function(): UDim2?
		if result.hasClearButton then
			return UDim2.fromOffset(0, (container.minHeight - tokens.Stroke.Standard) / 2)
		end
		return nil
	end, { result.hasClearButton, container.minHeight, tokens.Stroke.Standard })

	local ref12 = ReactUtils.useComposedRef(ref2, callback13)

	local createElement = React.createElement

	local udim_5 = UDim2.new(1, 0, 0, yOffset)
	local selection = {
		Selectable = result.Selectable and not isDisabled,
		NextSelectionUp = result.NextSelectionUp,
		NextSelectionDown = result.NextSelectionDown,
		NextSelectionLeft = result.NextSelectionLeft,
		NextSelectionRight = result.NextSelectionRight,
	}
	local stroke

	if v2 and container.strokeThickness then
		stroke = {
			Color = v2.Color3,
			Transparency = if isDisabled
				then blendTransparencies(v2.Transparency, Constants.DISABLED_TRANSPARENCY)
				else v2.Transparency,
			Thickness = container.strokeThickness,
			BorderStrokePosition =
				if state or hover then Enum.BorderStrokePosition.Center else Enum.BorderStrokePosition.Inner,
		}
	else
		stroke = nil
	end

	local v9 = {
		Size = udim_5,
		selection = selection,
		cursor = cursor,
		stroke = stroke,
		cornerRadius = result3,
		padding = {
			left = bindable:map(function(value)
				return UDim.new(0, standard) + value
			end),

			right = if result.trailingElement == nil and result.hasClearButton
				then UDim.new(0, standard)
				else bindable2:map(function(value)
					return UDim.new(0, standard) + value
				end),
			top = UDim.new(0, standard),
			bottom = UDim.new(0, standard),
		},
		onActivated = if not isDisabled then focus else nil,
		onStateChanged = onStateChanged,
		isDisabled = isDisabled2,
		backgroundStyle = if container.bgStyle
			then getDisabledStyle({
				Color3 = container.bgStyle.Color3,
				Transparency = if result.backgroundGradient then 0 else container.bgStyle.Transparency,
			}, isDisabled2)
			else nil,

		stateLayer = { affordance = StateLayerAffordance.None },
		layout = if small ~= nil
			then {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, small),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}
			else nil,

		tag = tag,
		testId = `{result.testId}--outer-container`,
	}

	return createElement(
		View,
		withCommonProps(result, v9),
		{
			DragDetector = dragDetector,
			Background = result.backgroundGradient,

			Leading = if result.leadingElement
				then React.createElement(View, {
					GroupTransparency = if isDisabled2 then Constants.DISABLED_TRANSPARENCY else nil,
					LayoutOrder = 1,
					tag = "col align-y-bottom self-stretch size-0-full auto-x",
					testId = `{result.testId}--leading`,
				}, result.leadingElement)
				else nil,

			TextBoxWrapper = React.createElement(if isMultiLine then ScrollView else View, {
				LayoutOrder = 2,
				selection = { Selectable = false },
				scroll = scroll,
				layout = layout,
				onCanvasPositionChanged = if isMultiLine then callback14 else nil,
				scrollingFrameRef = if isMultiLine then callback12 else nil,
				tag = "fill size-full clip",
			}, {
				TextContent = React.createElement(View, {
					Size = if v7 then UDim2.new(1, 0, 0, yOffset5) else nil,
					tag = {
						["fill size-full"] = not v7,
					},
					padding = if textPaddingOnParent then v6 else nil,
					selection = { Selectable = false },
					onActivated = if not isDisabled then focus else nil,
					stateLayer = { affordance = StateLayerAffordance.None },
				}, {
					TextBox = if not state2
						then React.createElement(
							memo,
							{
								text = text,
								placeholder = result.placeholder,
								textInputType = result.textInputType,
								fontStyle = fontStyle,
								textStyle = disabledStyle,
								isMultiLine = isMultiLine,
								isDisabled = isDisabled,
								ref = ref,
								tag = `{styleTags or ""} data-testid={result.testId}--textbox`,
								Size = if isMultiLine then udim_2 else nil,
								automaticSize = if result.maxLines then nil
									elseif hasMaxLines
									then (if isMultiLine and not state2 and state5 ~= "" then Enum.AutomaticSize.Y else nil)
									else mapBindable(result.text, function(kind)
										if isMultiLine and not state2 and kind ~= "" then
											return Enum.AutomaticSize.Y
										end
										return nil
									end),
								padding = padding,
								onFocusGained = onFocusGained,
								onFocusLost = if isMultiLine and isTouch then nil else callback7,
								onTextChanged = onTextChanged,
								onCursorPositionChanged = if isMultiLine then callback11 else nil,
								onInputChanged = onInputChanged,
								onInputEnded = onInputEnded,
								manualFocusRelease = if isTouch then result.manualFocusRelease else nil,
								shouldEmitReturnEvents = if isTouch and result.manualFocusRelease == true and result.alwaysMultiLine == true
									then true
									else nil,
								overlayNativeInput = nil,
							},
							{
								DragDetector = dragDetector,
								BoundsChecker = if isMultiLine
									then React.createElement(memo, {
										isBoundsChecker = true,
										fontStyle = fontStyle,
										textStyle = disabledStyle,
										Size = if textPaddingOnParent
											then UDim2.fromScale(1, 1)
											else UDim2.new(1, 0, 1, yOffset2),
										ref = ref3,
									})
									else nil,
							}
						)
						else nil,

					MobileTextBox = if isMultiLine and state2
						then React.createElement(memo, {
							text = text,
							placeholder = result.placeholder,
							textInputType = result.textInputType,
							fontStyle = fontStyle,
							textStyle = disabledStyle,
							isMultiLine = isMultiLine,
							isDisabled = isDisabled,
							padding = padding,
							ref = ref12,
							tag = `{styleTags or ""} data-testid={result.testId}--mobile-textbox`,
							Size = udim_3,
							onFocusLost = if isMultiLine and isTouch then callback7 else nil,
							onTextChanged = onTextChanged,
							onCursorPositionChanged = if isMultiLine then callback11 else nil,
							onInputEnded = onInputEnded,
							manualFocusRelease = if isTouch then result.manualFocusRelease else nil,
							shouldEmitReturnEvents = if isTouch and result.manualFocusRelease == true and result.alwaysMultiLine == true
								then true
								else nil,
							overlayNativeInput = nil,
						})
						else nil,
				}),
			}),

			Clear = if result.hasClearButton
				then React.createElement(View, {
					isDisabled = isDisabled,
					GroupTransparency = if isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
					LayoutOrder = 3,
					Visible = mapBindable(result.text, function(kind)
						return kind ~= ""
					end),
					tag = textInputVariants.clearButton.tag,
				}, {
					ClearButton = React.createElement(View, {
						onActivated = onActivated,
						padding = UDim.new(0, textInputVariants.clearButton.padding),
						Position = udim_4,
						stateLayer = { affordance = StateLayerAffordance.None },
						tag = "anchor-center-left auto-xy",
						testId = `{result.testId}--clear-button`,
					}, {
						Icon = React.createElement(Icon, {
							name = textInputVariants.clearButton.icon,
						}),
					}),
				})
				else nil,

			Trailing = if result.trailingElement
				then React.createElement(View, {
					GroupTransparency = if isDisabled2 then Constants.DISABLED_TRANSPARENCY else nil,
					LayoutOrder = 4,

					tag = {
						["col align-y-bottom self-stretch size-0-full auto-x"] = result.trailingAlignBottom == true,
						["row align-y-center size-0-full auto-x"] = result.trailingAlignBottom ~= true,
					},
					testId = `{result.testId}--trailing`,
				}, result.trailingElement)
				else nil,
		}
	)
end

return React.memo(React.forwardRef(InternalTextInput))