local foundation = game:GetService("CorePackages").Packages._Index.Foundation.Foundation
local parent = foundation.Parent
local AppBlox = script:FindFirstAncestor("AppBlox")
local appBloxParent = AppBlox.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local SharedFlags = require(appBloxParent.SharedFlags)
local FFlagAppBloxComposerLatestReturnHandler = SharedFlags.FFlagAppBloxComposerLatestReturnHandler
local FFlagComposerHeader = SharedFlags.FFlagComposerHeader
local defineFastFlag = game:DefineFastFlag("ComposerMultiLineCaretFix", false)
local defineFastFlag2 = game:DefineFastFlag("ComposerDraftTextBindingSync", false)

local components = foundation.Components
local Divider = require(components.Divider)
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
local composerDebug = require(script.Parent.composerDebug)
local measureTextLineCount = require(script.Parent.measureTextLineCount)
local useComposerFocusLock = require(script.Parent.useComposerFocusLock)
local useComposerKeyboardConnections = require(script.Parent.useComposerKeyboardConnections)
local enterReturnNewline = require(script.Parent.enterReturnNewline)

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
			[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged,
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
	local hasFooterElement = result.footerElement ~= nil
	local hasHeaderElement = FFlagComposerHeader and result.headerElement ~= nil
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
	local ref11 = React.useRef(isDisabled)
	ref11.current = isDisabled
	local isDisabled2 = result.isDisabled
		and result.trailingElement == nil
		and not hasFooterElement
		and not hasHeaderElement

	local preferredInput = usePreferredInput()
	local state2, setState2 = React.useState(false)
	local isTouch = preferredInput == Enum.PreferredInput.Touch
	React.useEffect(function()
		if isDisabled then
			setState2(false)
			setState(false)
		end
		return function() end
	end, { isDisabled })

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
		composerDebug.setEnabled(result.composerDebug == true)
		return function() end
	end, { result.composerDebug })

	local callback = React.useCallback(function()
		local current = ref.current or ref2.current
		if current and current.AbsoluteSize.X > 0 then
			return current.AbsoluteSize.X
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
			if defineFastFlag then
				setState4(getMultiLineTextHeight(fontSize, textLineCount.unclampedLineCount, lineHeight))
			else
				local v
				if textLineCount.boundsY and textLineCount.boundsY > 0 then
					v = math.ceil(textLineCount.boundsY)
				else
					v = multiLineTextHeight
				end

				setState4(math.max(v, textLineCount.lineCount * multiLineTextHeight))
			end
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

	local minLines = math.max(1, math.floor(result.minLines or 1))
	if result.maxLines then
		minLines = math.min(minLines, result.maxLines)
	end
	local v5 = if result.maxLines then math.max(minLines, state3) else math.max(minLines, result.numLines)
	local isMultiLine = if result.alwaysMultiLine then true else v5 > 1

	local v6 = isMultiLine and state2

	React.useEffect(function()
		if not hasMaxLines then
			return function() end
		end
		local bindableValue = getBindableValue(result.text)
		if bindableValue ~= ref6.current then
			composerDebug.log("syncFromParent", `len={utf8.len(bindableValue) or #bindableValue}`)
			ref6.current = bindableValue
			setState5(bindableValue)
			setState3(callback2(bindableValue))
			task.defer(function()
				setState3(callback2(bindableValue))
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

	local callback4 = React.useCallback(
		function()
			if isMultiLine and isTouch and not state2 then
				if ref.current and ref.current.Parent then
					ref5.current = ref.current.Text
				end
				setState2(true)
				return
			end

			local current = ref.current or ref2.current
			if current == nil then
				return
			end

			current:CaptureFocus()
			if result.focusBehavior == InputFocusBehavior.Highlight then
				task.spawn(callback3)
			end
		end,
		{
			callback3,
			result.focusBehavior,
			isMultiLine,
			isTouch,
			state2,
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
		local current = ref.current or ref2.current
		if current then
			return (current:IsFocused())
		end
		return nil
	end, {})

	local getSelectionStart = React.useCallback(function()
		local current = ref.current or ref2.current
		if current then
			return current.SelectionStart
		end
		return nil
	end, {})

	local getCursorPosition = React.useCallback(function()
		local current = ref.current or ref2.current
		if current then
			return current.CursorPosition
		end
		return nil
	end, {})

	local onActivated = React.useCallback(function()
		local current = ref.current or ref2.current
		if current then
			current.Text = ""
		end
	end, {})

	React.useImperativeHandle(
		p,
		function()
			return {
				getIsFocused = getIsFocused,
				focus = callback4,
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
			callback4,
			releaseFocus,
			setCursorPosition,
			setSelectionStart,
		}
	)

	local v7
	if FFlagAppBloxComposerLatestReturnHandler then
		v7 = {
			result.onChanged,
			result.onReturnPressed,
			isTouch,
			isMultiLine,
			result.maxLines,
			callback2,
			hasMaxLines,
		}
	else
		v7 = { result.onChanged, isMultiLine, result.maxLines, callback2, hasMaxLines }
	end
	local onTextChanged = React.useCallback(function(instance)
		if instance == nil or instance.Parent == nil or ref5.current ~= "" then
			return
		end

		if ref11.current then
			local text = instance.Text

			if defineFastFlag2 and hasMaxLines and text ~= "" and text ~= ref6.current then
				ref6.current = text
				setState5(text)
				setState3(callback2(text))
			end
			return
		end

		local text = instance.Text
		if ref9.current and text ~= "" then
			return
		end

		if
			FFlagAppBloxComposerLatestReturnHandler
			and result.onReturnPressed ~= nil
			and not isTouch
			and enterReturnNewline.isPlainReturnHeld()
		then
			local current = ref6.current
			local insertedNewline
			if typeof(current) == "string" then
				insertedNewline = enterReturnNewline.findInsertedNewline(current, text, instance.CursorPosition)
			end

			if insertedNewline ~= nil then
				composerDebug.log("returnNewline", "source=TextBox.Text plainEnter=true removed=true")
				instance.Text = current
				instance.CursorPosition = insertedNewline
				return
			end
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
	end, v7)

	local ref12 = React.useRef(false)

	local onInputChanged = React.useCallback(function(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			ref12.current = false
		end
	end, {})

	local callback5 = React.useCallback(function(_, input)
		if not ref12.current then
			return
		end

		ref12.current = false

		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		callback3()
	end, {
		setSelectionStart,
		setCursorPosition,
		callback3,
	})

	local callback6 = React.useCallback(function(current: string)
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

	local callback7 = React.useCallback(function(_, p: string)
		if result.onReturnPressed == nil then
			return
		end

		local now = os.clock()
		if now - ref10.current < 0.15 then
			composerDebug.log("returnSubmit", `source={p} skipped=debounced`)
			return
		end

		composerDebug.log("returnSubmit", `source={p}`)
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
					composerDebug.log("returnNewline", "source=UserInputService.InputBegan-shift engineInserted=true")
					callback6(currentText)
				end
			end)
			return
		end

		callback7(current, "UserInputService.InputBegan")
	end, { callback7, callback6 })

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

			setState(true)
			if result.onFocus then
				result.onFocus()
			end

			if flag then
				connect()
			end

			local focusBehavior = result.focusBehavior
			if focusBehavior == InputFocusBehavior.Clear then
				if ref.current then
					ref.current.Text = ""
				end
				if ref2.current then
					ref2.current.Text = ""
				end
			elseif focusBehavior == InputFocusBehavior.Highlight then
				ref12.current = true
			end
		end,
		{
			result.onFocus,
			isDisabled,
			result.focusBehavior,
			flag,
			connect,
		}
	)

	local onInputEnded = React.useCallback(function(a, b)
		callback5(a, b)
	end, { callback5 })

	local callback8 = React.useCallback(
		function(p, flag2: boolean, p2)
			composerDebug.log("textBox.FocusLost", `enterPressed={flag2}`)

			if flag then
				disconnect()
			end

			setState(false)
			ref12.current = false

			if isMultiLine then
				setState2(false)
			end

			if result.onFocusLost then
				result.onFocusLost(p2)
			end

			if flag2 and flag then
				callback7(p, "TextBox.FocusLost")
			end
		end,
		{
			isMultiLine,
			result.onFocusLost,
			flag,
			callback7,
			disconnect,
		}
	)

	local onStateChanged = React.useCallback(function(p)
		setHover(p == ControlState.Hover)
	end, {})

	local callback9 = React.useCallback(function(p, current: Vector2)
		ref7.current = current
		if result.onDragStarted then
			result.onDragStarted(p, current)
		end
	end, { result.onDragStarted })

	local callback10 = React.useCallback(function(p, vector2: Vector2)
		if result.onDrag then
			result.onDrag(p, vector2)
		end
	end, { result.onDrag })

	local callback11 = React.useCallback(function(p, current: Vector2)
		if ref7.current == current then
			callback4()
		else
			releaseFocus()
			setState(false)
		end
		ref7.current = nil
		if result.onDragEnded then
			result.onDragEnded(p, current)
		end
	end, { result.onDragEnded, callback4, releaseFocus })

	local multiLineTextHeight2 =
		if result.maxLines then getMultiLineTextHeight(fontSize, result.maxLines, lineHeight) else nil

	local multiLineTextHeight3 = getMultiLineTextHeight(fontSize, minLines, lineHeight)
	local result2 = React.useMemo(
		function()
			if result.maxLines then
				return math.clamp(
					math.max(multiLineTextHeight3, state4),
					multiLineTextHeight3,
					multiLineTextHeight2
				)
			end

			return getMultiLineTextHeight(fontSize, v5, lineHeight)
		end,
		{
			result.maxLines,
			multiLineTextHeight3,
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

	local v8, yOffset, yOffset2 = React.useMemo(
		function()
			local v = math.round((container.minHeight - v3 - getMultiLineTextHeight(fontSize, 1, lineHeight)) * 2) / 2

			local udim = UDim.new(0, math.floor(v / 2))
			local udim_2 = UDim.new(0, math.ceil(v / 2))
			if hasFooterElement then
				local offset = math.min(tokens.Size.Size_100, udim_2.Offset)
				udim += UDim.new(0, offset)
				udim_2 -= UDim.new(0, offset)
			end
			local sum = result2 + math.round(v)
			local sum2 = sum + v3

			return {
				top = udim,
				bottom = udim_2,
				left = UDim.new(0, 0),
				right = UDim.new(0, 0),
			}, sum2, sum
		end,
		{
			container.minHeight,
			v3,
			v4,
			fontSize,
			result2,
			lineHeight,
			hasFooterElement,
			tokens,
		}
	)

	local yOffset3 = v8.bottom.Offset + v8.top.Offset
	local v9 = isMultiLine and result.maxLines ~= nil and not state2
	local textPaddingOnParent = result.textPaddingOnParent == true
	local v10 = textPaddingOnParent and v9
	local v11 = textPaddingOnParent and not v10
	local padding = if textPaddingOnParent then nil else v8
	local yOffset4 = if textPaddingOnParent then result2 else result2 + yOffset3

	local v12 = if textPaddingOnParent then state4 else state4 + yOffset3

	local yOffset5 = if v9 then math.max(yOffset4, v12) else yOffset4

	local yOffset6 = if v11 then yOffset5 + yOffset3 else yOffset5

	local udim_2 = UDim2.new(1, 0, 0, yOffset5)
	local udim_3 = UDim2.new(1, 0, 0, yOffset4)

	React.useEffect(function()
		if result.maxLines then
			composerDebug.log("layout", `lineCount={v5} borderFrameHeight={yOffset}`)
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

	local callback12 = React.useCallback(function(p)
		local current = ref4.current
		local refCurrent = ref3.current
		if current == nil or refCurrent == nil then
			return
		end

		local product = p.TextSize * p.LineHeight
		local y = current.CanvasPosition.Y

		refCurrent.Text = truncateTextToCursor(p)
		local y2 = refCurrent.TextBounds.Y

		local sum = y - v8.top.Offset + v8.bottom.Offset

		local y3 = y + current.AbsoluteSize.Y - v8.top.Offset - v8.bottom.Offset

		if sum > y2 - product then
			current.CanvasPosition += Vector2.new(0, y2 - product - sum)
		end

		if y2 > y3 then
			current.CanvasPosition += Vector2.new(0, y2 - y3)
		end
	end, { v8 })

	local callback13
	if defineFastFlag then
		callback13 = React.useCallback(function(object)
			if not object:IsFocused() then
				return
			end

			object.CursorPosition = object.CursorPosition
			callback12(object)
		end, { callback12 })
	end

	local callback14 = React.useCallback(function(current)
		if current == nil then
			return
		end

		ref4.current = current
		current.ClipsDescendants = true
		current.CanvasPosition = ref8.current
	end, {})

	local callback15 = React.useCallback(function(textBox)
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

	local callback16 = React.useCallback(function(scrollingFrame)
		ref8.current = scrollingFrame.CanvasPosition
	end, {})

	local dragDetector = React.useMemo(
		function()
			if not result.onDragStarted and not result.onDrag and not result.onDragEnded then
				return nil
			end

			return React.createElement("UIDragDetector", {
				DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
				[React.Event.DragStart] = callback9,
				[React.Event.DragContinue] = callback10,
				[React.Event.DragEnd] = callback11,
				Enabled = not state and not isDisabled,
			})
		end,
		{
			callback9,
			callback10,
			callback11,
			state,
			isDisabled,
			result.onDragStarted,
			result.onDrag,
			result.onDragEnded,
		}
	)

	local left = useBindable(if result.horizontalPadding then result.horizontalPadding.left or UDim.new(0, 0) else UDim.new(0, 0))

	local bindable = useBindable(if result.horizontalPadding then result.horizontalPadding.right or UDim.new(0, 0) else UDim.new(0, 0))

	local udim_4 = React.useMemo(function(): UDim2?
		if result.hasClearButton then
			return UDim2.fromOffset(0, (container.minHeight - tokens.Stroke.Standard) / 2)
		end
		return nil
	end, { result.hasClearButton, container.minHeight, tokens.Stroke.Standard })

	local ref13 = ReactUtils.useComposedRef(ref2, callback15)

	local layout2
	if small ~= nil then
		layout2 = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, small),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}
	end

	local createElement = React.createElement

	local udim_5 = UDim2.new(1, 0, 0, yOffset)
	local y = Enum.AutomaticSize.Y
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

	local v13 = {
		Size = udim_5,
		AutomaticSize = y,
		selection = selection,
		cursor = cursor,
		stroke = stroke,
		cornerRadius = result3 or UDim.new(0, if result.radius then tokens.Radius[result.radius] else container.radius),
		padding = {
			left = UDim.new(0, standard),
			right = UDim.new(0, standard),
			top = UDim.new(0, standard),
			bottom = UDim.new(0, standard),
		},
		onActivated = if not isDisabled then callback4 else nil,
		onStateChanged = onStateChanged,
		isDisabled = isDisabled2,
		backgroundStyle = if container.bgStyle
			then getDisabledStyle({
				Color3 = container.bgStyle.Color3,
				Transparency = if result.backgroundGradient then 0 else container.bgStyle.Transparency,
			}, isDisabled2)
			else nil,

		stateLayer = { affordance = StateLayerAffordance.None },
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
		tag = "col",
		testId = `{result.testId}--outer-container`,
	}

	return createElement(
		View,
		withCommonProps(result, v13),
		{
			DragDetector = dragDetector,
			Background = result.backgroundGradient,
			Header = if hasHeaderElement
				then React.createElement(React.Fragment, nil, {
					Content = React.createElement(View, {
						LayoutOrder = -1,
						tag = "size-full-0 auto-y",
						testId = `{result.testId}--header`,
					}, result.headerElement),
					Divider = React.createElement(Divider, {
						LayoutOrder = 0,
						testId = `{result.testId}--header-divider`,
					}),
				})
				else nil,

			InputRow = React.createElement(View, {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, yOffset2),
				layout = layout2,
				padding = {
					left = left,
					right = if result.trailingElement == nil and result.hasClearButton then UDim.new(0, 0) else bindable,
				},

				tag = tag,
				testId = `{result.testId}--input-row`,
			}, {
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
					testId = `{result.testId}--viewport`,
					padding = if v10 then v8 else nil,
					selection = { Selectable = false },
					scroll = scroll,
					layout = layout,
					onCanvasPositionChanged = if isMultiLine then callback16 else nil,
					scrollingFrameRef = if isMultiLine then callback14 else nil,
					tag = "fill size-full clip",
				}, {
					TextContent = React.createElement(View, {
						Size = if v9 then UDim2.new(1, 0, 0, yOffset6) else nil,
						tag = {
							["fill size-full"] = not v9,
						},
						padding = if v11 then v8 else nil,
						selection = { Selectable = false },
						onActivated = if not isDisabled then callback4 else nil,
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
									onFocusLost = if isMultiLine and isTouch then nil else callback8,
									onTextChanged = onTextChanged,
									onCursorPositionChanged = if isMultiLine then callback12 else nil,
									onAbsoluteSizeChanged = if defineFastFlag and isMultiLine then callback13 else nil,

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
												else UDim2.new(1, 0, 1, yOffset3),
											ref = ref3,
										})
										else nil,
								}
							)
							else nil,

						MobileFocusTarget = if isMultiLine and isTouch and not state2 and not isDisabled
							then React.createElement(View, {
								onActivated = callback4,
								selection = { Selectable = false },
								stateLayer = { affordance = StateLayerAffordance.None },
								tag = "size-full",
								testId = `{result.testId}--mobile-focus-target`,
								ZIndex = 2,
							})
							else nil,

						MobileTextBox = if v6
							then React.createElement(memo, {
								text = text,
								placeholder = result.placeholder,
								textInputType = result.textInputType,
								fontStyle = fontStyle,
								textStyle = disabledStyle,
								isMultiLine = isMultiLine,
								isDisabled = isDisabled,
								padding = padding,
								ref = ref13,
								tag = `{styleTags or ""} data-testid={result.testId}--mobile-textbox`,
								Size = udim_3,
								onFocusGained = onFocusGained,
								onFocusLost = if isMultiLine and isTouch then callback8 else nil,
								onTextChanged = onTextChanged,
								onCursorPositionChanged = if isMultiLine then callback12 else nil,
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
			}),

			Footer = if hasFooterElement
				then React.createElement(View, {
					LayoutOrder = 2,
					tag = "size-full-0 auto-y",
					testId = `{result.testId}--footer`,
				}, result.footerElement)
				else nil,
		}
	)
end

return React.memo(React.forwardRef(InternalTextInput))