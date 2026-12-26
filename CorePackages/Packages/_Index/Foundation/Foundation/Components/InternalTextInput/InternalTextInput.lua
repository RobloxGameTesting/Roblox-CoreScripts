local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local Components = Foundation.Components
local Icon = require(Components.Icon)
local Padding = require(Components.Padding)
local ScrollView = require(Components.ScrollView)
local Types = require(Components.Types)
local View = require(Components.View)

local Constants = require(Foundation.Constants)
local blendTransparencies = require(Foundation.Utility.blendTransparencies)
local getBindableValue = require(Foundation.Utility.getBindableValue)
local getDisabledStyle = require(Foundation.Utility.getDisabledStyle)
local getMultiLineTextHeight = require(Foundation.Utility.getMultiLineTextHeight)
local isPluginSecurity = require(Foundation.Utility.isPluginSecurity)
local mapBindable = require(Foundation.Utility.mapBindable)
local normalizeFontFace = require(Foundation.Utility.normalizeFontFace)
local truncateTextToCursor = require(script.Parent.truncateTextToCursor)
local useBindable = require(Foundation.Utility.useBindable)
local usePreferredInput = require(Foundation.Utility.usePreferredInput)
local useStyleTags = require(Foundation.Providers.Style.useStyleTags)
local useTextInputVariants = require(Components.TextInput.useTextInputVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputFocusBehavior = require(Foundation.Enums.InputFocusBehavior)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local Radius = require(Foundation.Enums.Radius)

local ControlState = require(Foundation.Enums.ControlState)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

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
			Interactable = props.Interactable,
			PlaceholderText = props.placeholder,
			TextInputType = if isPluginSecurity() then props.textInputType else nil,
			Size = if props.Size ~= nil then props.Size else UDim2.fromScale(1, 1),
			AutomaticSize = props.automaticSize,
			Text = if isBoundsChecker then nil else props.text,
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

local function InternalTextInput(input, p)
	if input.Selectable == nil then
		input.Selectable = true
	end

	local result = withDefaults(input, v)
	local tokens = useTokens()
	local numLines = math.max(1, result.numLines)
	local isMultiLine = numLines > 1

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef("")
	local ref6 = React.useRef(getBindableValue(result.text))

	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(Vector2.zero)

	local state, setState = React.useState(false)
	local state2, setState2 = React.useBinding(false)
	local callback = React.useCallback(function(flag: boolean)
		setState2(flag)
		setState(flag)
	end, {})

	local textInputVariants = useTextInputVariants(
		tokens, result.size, result.variant, result.radius, state, result.hasError
	)
	local container = textInputVariants.container
	local styleTags = useStyleTags(textInputVariants.textBox.tag)

	local preferredInput = usePreferredInput()
	local state3, setState3 = React.useState(false)
	local isTouch = preferredInput == Enum.PreferredInput.Touch

	local standard = tokens.Stroke.Standard
	local v2 = math.ceil(standard) * 2
	local thick = tokens.Stroke.Thick
	local v3 = math.ceil(thick) * 2

	local disabledStyle = getDisabledStyle(tokens.Color.Content.Emphasis, result.isDisabled)
	local fontStyle = textInputVariants.textBox.fontStyle
	local fontSize = fontStyle.FontSize
	local lineHeight = fontStyle.LineHeight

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

	local callback2 = React.useCallback(function()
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
				task.spawn(callback2)
			end
		end,
		{
			callback2,
			result.focusBehavior,
		}
	)

	local releaseFocus = React.useCallback(function()
		if ref.current then
			ref.current:ReleaseFocus()
		end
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

	local onTextChanged = React.useCallback(function(guiObject)
		if guiObject == nil or guiObject.Parent == nil or ref5.current ~= "" then
			return
		end

		local text = guiObject.Text
		if text == ref6.current then
			return
		end
		ref6.current = text

		if isMultiLine and ref3.current then
			ref3.current.Text = text
		end

		result.onChanged(text)
	end, { result.onChanged, isMultiLine, state3 })

	local ref9 = React.useRef(false)

	local onFocusGained = React.useCallback(
		function()
			if result.isDisabled then
				return
			end

			if isMultiLine and isTouch then
				if ref.current and ref.current.Parent then
					ref5.current = ref.current.Text
				end
				setState3(true)
			end

			callback(true)
			if result.onFocus then
				result.onFocus()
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
				ref9.current = true
			end
		end,
		{
			result.onFocus,
			result.isDisabled,
			isTouch,
			isMultiLine,
			result.focusBehavior,
		}
	)

	local onInputChanged = React.useCallback(function(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			ref9.current = false
		end
	end, {})

	local onInputEnded = React.useCallback(function(_, input)
		if not ref9.current then
			return
		end

		ref9.current = false

		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		callback2()
	end, {
		setSelectionStart,
		setCursorPosition,
		callback2,
	})

	local callback3 = React.useCallback(
		function(_, flag: boolean, p)
			callback(false)
			ref9.current = false

			if isMultiLine then
				setState3(false)
			end

			if result.onFocusLost then
				result.onFocusLost(p)
			end

			if flag and result.onReturnPressed then
				result.onReturnPressed()
			end
		end,
		{ result.onReturnPressed, isMultiLine, result.onFocusLost }
	)

	local callback4 = React.useCallback(function(p, current: Vector2)
		ref7.current = current
		if result.onDragStarted then
			result.onDragStarted(p, current)
		end
	end, { result.onDragStarted })

	local callback5 = React.useCallback(function(p, vector2: Vector2)
		if result.onDrag then
			result.onDrag(p, vector2)
		end
	end, { result.onDrag })

	local callback6 = React.useCallback(function(p, current: Vector2)
		if ref7.current == current then
			focus()
		else
			releaseFocus()
			callback(false)
		end
		ref7.current = nil
		if result.onDragEnded then
			result.onDragEnded(p, current)
		end
	end, { result.onDragEnded })

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, container.radius),
			offset = tokens.Stroke.Thick,
			borderWidth = tokens.Stroke.Thick,
		}
	end, { tokens, container.radius })

	local multiLineTextHeight = React.useMemo(function()
		return getMultiLineTextHeight(fontSize, numLines, lineHeight)
	end, { fontSize, numLines, lineHeight })

	local padding, yOffset = React.useMemo(
		function()
			local v = math.round((container.minHeight - v2 - getMultiLineTextHeight(fontSize, 1, lineHeight)) * 2) / 2

			local udim = UDim.new(0, math.floor(v / 2))
			local udim_2 = UDim.new(0, math.ceil(v / 2))
			local sum = multiLineTextHeight + math.round(v) + v2

			return {
				top = udim,
				bottom = udim_2,
				left = UDim.new(0, 0),
				right = UDim.new(0, 0),
			}, sum
		end,
		{
			container.minHeight,
			v2,
			v3,
			fontSize,
			multiLineTextHeight,
			lineHeight,
		}
	)

	local padding2 = React.useMemo(function()
		return {
			left = if result.horizontalPadding then result.horizontalPadding.innerLeft else nil,
			right = if result.horizontalPadding then result.horizontalPadding.innerRight else nil,
		}
	end, { result.horizontalPadding })

	local yOffset2 = padding.bottom.Offset + padding.top.Offset
	local udim = UDim2.new(1, 0, 0, multiLineTextHeight + yOffset2)

	local layout = React.useMemo(function()
		if isMultiLine then
			return {
				FillDirection = Enum.FillDirection.Vertical,
				ItemLineAlignment = Enum.ItemLineAlignment.Center,
			}
		end
		return nil
	end, { isMultiLine })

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

	local callback7 = React.useCallback(function(p)
		local current = ref4.current
		local refCurrent = ref3.current
		if current == nil or refCurrent == nil then
			return
		end

		local product = p.TextSize * p.LineHeight
		local y = current.CanvasPosition.Y

		refCurrent.Text = truncateTextToCursor(p)
		local y2 = refCurrent.TextBounds.Y

		local sum = y - padding.top.Offset + padding.bottom.Offset

		local y3 = y + current.AbsoluteSize.Y - padding.top.Offset - padding.bottom.Offset

		if sum > y2 - product then
			current.CanvasPosition += Vector2.new(0, y2 - product - sum)
		end

		if y2 > y3 then
			current.CanvasPosition += Vector2.new(0, y2 - y3)
		end
	end, { padding })

	local callback8 = React.useCallback(function(current)
		if current == nil then
			return
		end

		ref4.current = current
		current.ClipsDescendants = true
		current.CanvasPosition = ref8.current
	end, {})

	local callback9 = React.useCallback(function(textBox)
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

	local callback10 = React.useCallback(function(scrollingFrame)
		ref8.current = scrollingFrame.CanvasPosition
	end, {})

	local dragDetector = React.useMemo(function()
		if not result.onDragStarted and not result.onDrag and not result.onDragEnded then
			return nil
		end

		return React.createElement("UIDragDetector", {
			DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
			[React.Event.DragStart] = callback4,
			[React.Event.DragContinue] = callback5,
			[React.Event.DragEnd] = callback6,
			Enabled = not state and not result.isDisabled,
		})
	end, { callback4, callback5, callback6, state, result.isDisabled })

	local bindable = useBindable(if result.horizontalPadding then result.horizontalPadding.left or UDim.new(0, 0) else UDim.new(0, 0))

	local bindable2 = useBindable(if result.horizontalPadding then result.horizontalPadding.right or UDim.new(0, 0) else UDim.new(0, 0))

	local udim_2 = React.useMemo(function(): UDim2?
		if result.hasClearButton then
			return UDim2.fromOffset(0, (container.minHeight - tokens.Stroke.Standard) / 2)
		end
		return nil
	end, { result.hasClearButton, container.minHeight, tokens.Stroke.Standard })

	local ref10 = ReactUtils.useComposedRef(ref2, callback9)

	local createElement = React.createElement

	local inputRef = result.inputRef
	local udim_3 = UDim2.new(1, 0, 0, yOffset)
	local selection = {
		Selectable = result.Selectable and not result.isDisabled,
		NextSelectionUp = result.NextSelectionUp,
		NextSelectionDown = result.NextSelectionDown,
		NextSelectionLeft = result.NextSelectionLeft,
		NextSelectionRight = result.NextSelectionRight,
	}
	local stroke

	if container.strokeStyle and container.strokeThickness then
		stroke = {
			Color = container.strokeStyle.Color3,
			Transparency = if result.isDisabled
				then blendTransparencies(
					container.strokeStyle.Transparency,
					Constants.DISABLED_TRANSPARENCY
				)
				else container.strokeStyle.Transparency,
			Thickness = container.strokeThickness,
			BorderStrokePosition = if state then Enum.BorderStrokePosition.Center else Enum.BorderStrokePosition.Inner,
		}
	else
		stroke = nil
	end

	local v4 = {
		ref = inputRef,
		Size = udim_3,
		selection = selection,
		cursor = cursor,
		stroke = stroke,
		cornerRadius = if result.radius == Radius.Circle then UDim.new(0, math.ceil(container.minHeight / 2)) else nil,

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
		onActivated = if not result.isDisabled then focus else nil,
		isDisabled = result.isDisabled,

		backgroundStyle = if result.backgroundGradient
			then getDisabledStyle({
				Color3 = Color3.new(1, 1, 1),
				Transparency = 0.001,
			}, result.isDisabled)
			elseif container.bgStyle then getDisabledStyle({
				Color3 = container.bgStyle.Color3,
				Transparency = container.bgStyle.Transparency,
			}, result.isDisabled)
			else nil,

		stateLayer = { affordance = StateLayerAffordance.None },
		tag = container.tag,
		testId = `{result.testId}--outer-container`,
	}

	return createElement(
		View,
		withCommonProps(result, v4),
		{
			DragDetector = dragDetector,
			Background = result.backgroundGradient,

			Leading = if result.leadingElement
				then React.createElement(View, {
					GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
					LayoutOrder = 1,
					tag = "size-0-full auto-x",
					testId = `{result.testId}--leading`,
				}, result.leadingElement)
				else nil,

			TextBoxWrapper = React.createElement(if isMultiLine then ScrollView else View, {
				LayoutOrder = 2,
				selection = { Selectable = false },
				scroll = scroll,
				layout = layout,
				onCanvasPositionChanged = if isMultiLine then callback10 else nil,
				scrollingFrameRef = if isMultiLine then callback8 else nil,
				padding = padding2,
				tag = "fill size-full clip",
				testId = `{result.testId}--textbox-wrapper`,
			}, {
				TextBox = if not state3
					then React.createElement(memo, {
						text = result.text,
						placeholder = result.placeholder,
						textInputType = result.textInputType,
						fontStyle = fontStyle,
						textStyle = disabledStyle,
						isMultiLine = isMultiLine,
						isDisabled = result.isDisabled,
						ref = ref,
						tag = `{styleTags or ""} data-testid={result.testId}--textbox`,
						Interactable = if dragDetector ~= nil then state2 else nil,
						Size = if isMultiLine then udim else nil,
						automaticSize = mapBindable(result.text, function(kind)
							if isMultiLine and not state3 and kind ~= "" then
								return Enum.AutomaticSize.Y
							end
							return nil
						end),
						padding = padding,
						onFocusGained = onFocusGained,
						onFocusLost = if isMultiLine and isTouch then nil else callback3,
						onTextChanged = onTextChanged,
						onCursorPositionChanged = if isMultiLine then callback7 else nil,
						onInputChanged = onInputChanged,
						onInputEnded = onInputEnded,
					}, {
						BoundsChecker = if isMultiLine
							then React.createElement(memo, {
								isBoundsChecker = true,
								fontStyle = fontStyle,
								textStyle = disabledStyle,
								Size = UDim2.new(1, 0, 1, yOffset2),
								ref = ref3,
							})
							else nil,
					})
					else nil,

				MobileTextBox = if isMultiLine and state3
					then React.createElement(memo, {
						text = result.text,
						placeholder = result.placeholder,
						textInputType = result.textInputType,
						fontStyle = fontStyle,
						textStyle = disabledStyle,
						isMultiLine = isMultiLine,
						isDisabled = result.isDisabled,
						padding = padding,
						ref = ref10,
						tag = `{styleTags or ""} data-testid={result.testId}--mobile-textbox`,
						Interactable = if dragDetector ~= nil then state2 else nil,
						Size = udim,
						onFocusLost = if isMultiLine and isTouch then callback3 else nil,
						onTextChanged = onTextChanged,
						onCursorPositionChanged = if isMultiLine then callback7 else nil,
					})
					else nil,
			}),

			Clear = if result.hasClearButton
				then React.createElement(View, {
					isDisabled = result.isDisabled,
					GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
					LayoutOrder = 3,
					Visible = mapBindable(result.text, function(kind)
						return kind ~= ""
					end),
					tag = textInputVariants.clearButton.tag,
				}, {
					ClearButton = React.createElement(View, {
						onActivated = onActivated,
						padding = UDim.new(0, textInputVariants.clearButton.padding),
						Position = udim_2,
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
					GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
					LayoutOrder = 4,
					tag = "size-0-full auto-x",
					testId = `{result.testId}--trailing`,
				}, result.trailingElement)
				else nil,
		}
	)
end

return React.memo(React.forwardRef(InternalTextInput))