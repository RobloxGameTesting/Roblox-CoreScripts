local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local TextService = game:GetService("TextService")

local FFlagMomentsTextOverlayFixedContrast = require(MomentsCommon.Flags.FFlagMomentsTextOverlayFixedContrast)

local FFlagMomentsTextOverlayChipGrowAboveKeyboard = require(MomentsCommon.Flags.FFlagMomentsTextOverlayChipGrowAboveKeyboard)
local FFlagMomentsTextOverlayEdgeClipFix = require(MomentsCommon.Flags.FFlagMomentsTextOverlayEdgeClipFix)
local FFlagMomentsTextOverlayV2Redesign = require(MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign)
local GetFFlagMomentsStickerButton = require(MomentsCommon.Flags.GetFFlagMomentsStickerButton)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local View = Foundation.View

local useCallback = React.useCallback
local useState = React.useState

local MomentsTypes = require(parent.MomentsTypes)
local TextOverlaySelectionControls = require(MomentsCommon.Components.TextOverlaySelectionControls)
local insertNewlineAtCursor = require(MomentsCommon.Utils.insertNewlineAtCursor)

local byFont = { [Enum.Font.LuckiestGuy] = 0.12 }

local byFont2 = { [Enum.Font.Bangers] = 0.08 }

local color = Color3.fromHex("FFFFFF")

local function composeScale(scale: number, additionalScale) -- 1 equivalent call inferred from this helper
	if additionalScale == nil then
		return scale
	end
	if typeof(additionalScale) == "number" then
		return scale * additionalScale
	end
	return additionalScale:map(function(value: number)
		return scale * value
	end)
end

local function TextOverlay(props)
	local overlayEdit
	if GetFFlagMomentsStickerButton() then
		overlayEdit = props.overlayEdit or props.textOverlayEdit
	else
		overlayEdit = props.textOverlayEdit
	end

	local contrast
	if FFlagMomentsTextOverlayFixedContrast then
		contrast = Foundation.Hooks.useTokens().DarkMode.System.Contrast
	end

	local state, setState
	local preferredInput
	local groupTransparency
	if FFlagMomentsTextOverlayV2Redesign then
		state, setState = useState(false)

		preferredInput = Responsive.usePreferredInput()

		groupTransparency = React.useBinding(0)
	end
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local callback = useCallback(function(_, current: Vector2)
		if props.containerRef and props.containerRef.current then
			ref2.current = current
		end

		if setState and props.selected == true then
			setState(true)
		end
		if props.onDragBegin then
			props.onDragBegin()
		end
	end, { props.containerRef, props.onDragBegin, props.selected })

	local callback2 = useCallback(function(_, vector2: Vector2)
		if props.onDragContinue then
			props.onDragContinue(vector2)
		end
	end, { props.onDragContinue })

	local callback3 = useCallback(function(_, current: Vector2)
		if ref2.current == current and props.onActivated then
			props.onActivated()
		end

		if props.onDragEnd then
			props.onDragEnd()
		end
		if setState and props.selected == true then
			setState(false)
		end
	end, { props.onActivated, props.onDragEnd, props.selected })

	local uiDragDetector = React.useMemo(function()
		if not props.draggable then
			return nil
		end

		return React.createElement("UIDragDetector", {
			BoundingBehavior = Enum.UIDragDetectorBoundingBehavior.EntireObject,
			BoundingUI = props.boundingUI,
			DragStyle = Enum.UIDragDetectorDragStyle.TranslatePlane,
			ref = ref,
			ReferenceUIInstance = props.referenceUI or props.boundingUI,
			ResponseStyle = Enum.UIDragDetectorResponseStyle.Scale,
			[React.Event.DragStart] = callback,
			[React.Event.DragContinue] = callback2,
			[React.Event.DragEnd] = callback3,
		})
	end, { props.boundingUI, props.draggable, props.referenceUI, callback, callback2, callback3 })

	local size = props.size
	local wrapWidth
	if FFlagMomentsTextOverlayV2Redesign and props.editable == true then
		wrapWidth = React.createElement("UISizeConstraint", {
			MaxSize = Vector2.new(300, math.huge),
		})
	end

	local v = if FFlagMomentsTextOverlayV2Redesign then byFont[overlayEdit.textOverlayStyle.font] else nil

	local offset = if v then math.ceil(overlayEdit.textOverlayStyle.fontSize * v) else 0

	local v2 = if props.fitToContent ~= nil then props.fitToContent else props.size == nil
	local v3 = 0
	local x = 0
	if FFlagMomentsTextOverlayV2Redesign and v2 then
		local v4 = byFont2[overlayEdit.textOverlayStyle.font] or 0.03

		v3 = math.ceil(overlayEdit.textOverlayStyle.fontSize * v4)

		if FFlagMomentsTextOverlayEdgeClipFix then
			x = math.ceil(TextService:GetTextSize(
				" ",
				overlayEdit.textOverlayStyle.fontSize,
				overlayEdit.textOverlayStyle.font,
				Vector2.new(1_000_000, 1_000_000)
			).X)
		end

		local x2 = 276 - v3 - x * 2
		local textSize = TextService:GetTextSize(
			overlayEdit.text,
			overlayEdit.textOverlayStyle.fontSize,
			overlayEdit.textOverlayStyle.font,
			Vector2.new(x2, 1_000_000)
		)

		size = UDim2.fromOffset(
			math.ceil(textSize.X) + v3 + x * 2,
			math.ceil(textSize.Y) + offset
		)
		wrapWidth = nil
	end

	local offset2 = v3 + x
	local fontQuirkPadding
	if v or offset2 > 0 then
		fontQuirkPadding = React.createElement("UIPadding", {
			PaddingLeft = if x > 0 then UDim.new(0, x) else nil,
			PaddingTop = if v then UDim.new(0, offset) else nil,
			PaddingRight = if offset2 > 0 then UDim.new(0, offset2) else nil,
		})
	end

	local isTouch = FFlagMomentsTextOverlayV2Redesign
		and FFlagMomentsTextOverlayChipGrowAboveKeyboard
		and props.editable == true
		and preferredInput == Responsive.Input.Touch

	local callback4 = useCallback(function(instance)
		local text = instance.Text
		task.defer(function()
			if instance.Parent == nil or instance.Text ~= text then
				return
			end
			local text2, cursorPosition = insertNewlineAtCursor(instance.Text, instance.CursorPosition)
			instance.Text = text2
			instance.CursorPosition = cursorPosition
		end)
	end, {})

	local textInput = React.createElement("TextBox", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
		Font = overlayEdit.textOverlayStyle.font,
		Interactable = props.editable == true,

		MultiLine = FFlagMomentsTextOverlayV2Redesign and props.editable == true,
		ManualFocusRelease = if isTouch then true else nil,
		ShouldEmitReturnEvents = if isTouch then true else nil,
		[React.Event.ReturnPressedFromOnScreenKeyboard] = if isTouch then callback4 else nil,

		Text = overlayEdit.text,
		TextColor3 = overlayEdit.textOverlayStyle.fontColor,
		TextSize = overlayEdit.textOverlayStyle.fontSize,
		TextXAlignment = overlayEdit.textOverlayStyle.textXAlignment,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
		Selectable = props.editable == true,
		Size = size,
		Visible = if props.textVisible == false then false else nil,
		ZIndex = overlayEdit.zIndex,
		ref = props.textBoxRef,
		[React.Change.Text] = props.onTextChanged,
	}, {
		WrapWidth = wrapWidth,
		FontQuirkPadding = fontQuirkPadding,
	})

	local props2 = {
		ref = props.containerRef,
		onActivated = props.onActivated,
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		Position = overlayEdit.position,
		Rotation = overlayEdit.rotation,
		scale = composeScale(overlayEdit.scale, props.additionalScale), -- inferred equivalent call
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		ZIndex = overlayEdit.zIndex,
	}
	local vector2 = Vector2.new(300, math.huge)

	if FFlagMomentsTextOverlayV2Redesign and props.selected == true then
		local visible = preferredInput == Responsive.Input.Pointer and not state

		local props3 = {
			GroupTransparency = groupTransparency,
			scale = props2.scale,
			sizeConstraint = { MaxSize = vector2 },
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			tag = "auto-xy padding-medium radius-medium bg-contrast",
		}
		if FFlagMomentsTextOverlayFixedContrast then
			props3.backgroundStyle = contrast
			props3.tag = "auto-xy padding-medium radius-medium"
		end
		local chip = React.createElement(View, props3, { TextInput = textInput })

		local selection = React.createElement(View, {
			padding = {
				bottom = UDim.new(0, 4),
				left = UDim.new(0, 4),
				right = UDim.new(0, 4),
				top = UDim.new(0, 4),
			},
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			stroke = {
				Color = color,
				Thickness = 1.5,
				Transparency = if visible then 0.45 else 1,
			},
			tag = "auto-xy radius-medium",
			ZIndex = 1,
		}, { Chip = chip })

		props2.scale = nil
		props2.tag = "position-center-center anchor-center-center auto-xy"
		return React.createElement(View, props2, {
			UIDragDetector = uiDragDetector,
			Selection = selection,
			SelectionControls = React.createElement(TextOverlaySelectionControls, {
				borderGap = 4,
				containerRef = props.containerRef,
				onRotationChanged = props.onRotationChanged,
				onScaleChanged = props.onScaleChanged,
				rotation = overlayEdit.rotation,
				scale = overlayEdit.scale,
				visible = visible,
			}),
		})
	end

	if FFlagMomentsTextOverlayV2Redesign then
		local props3 = {
			GroupTransparency = groupTransparency,
			scale = props2.scale,
			sizeConstraint = { MaxSize = vector2 },
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			tag = "auto-xy padding-medium radius-medium bg-contrast",
		}
		if FFlagMomentsTextOverlayFixedContrast then
			props3.backgroundStyle = contrast
			props3.tag = "auto-xy padding-medium radius-medium"
		end
		local chip = React.createElement(View, props3, { TextInput = textInput })

		props2.scale = nil
		props2.tag = "position-center-center anchor-center-center auto-xy"
		return React.createElement(View, props2, {
			UIDragDetector = uiDragDetector,
			Chip = chip,
		})
	end

	props2.tag = "position-center-center anchor-center-center auto-xy padding-medium radius-medium bg-contrast"
	props2.sizeConstraint = { MaxSize = vector2 }
	if FFlagMomentsTextOverlayFixedContrast then
		props2.backgroundStyle = contrast
		props2.tag = "position-center-center anchor-center-center auto-xy padding-medium radius-medium"
	end
	return React.createElement(View, props2, {
		UIDragDetector = uiDragDetector,
		TextInput = textInput,
	})
end

return TextOverlay