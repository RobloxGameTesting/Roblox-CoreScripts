local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local FFlagMomentsTextOverlayV2Redesign = require(MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local View = Foundation.View
local Icon = Foundation.Icon

local BuilderIcons = if FFlagMomentsTextOverlayV2Redesign then require(parent.BuilderIcons) else nil

local useTextOverlayPreviewGestures = require(MomentsCommon.Hooks.useTextOverlayPreviewGestures)

local color = Color3.fromHex("FFFFFF")

local color2 = Color3.fromHex("121215")
local style = { Color3 = Color3.fromHex("FFFFFF"), Transparency = 0 }

local udim = UDim.new(1, 0)

local function createBorderCornerHandle(kind: string, onResizeHandleInputBegan, isPointer: boolean)
	local horizontal = React.createElement("Frame", {
		AnchorPoint = Vector2.new(if kind == "TL" or kind == "BL" then 0 else 1, 0.5),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 3),
		ZIndex = 10,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = udim }),
	})

	local vertical = React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, if kind == "TL" or kind == "TR" then 0 else 1),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(3, 14),
		ZIndex = 10,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = udim }),
	})

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(24, 24),
		ZIndex = 10,
	}, {
		Horizontal = horizontal,
		Vertical = vertical,
		HitArea = if isPointer
			then React.createElement("ImageButton", {
				Active = true,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 11,
				[React.Event.MouseButton1Down] = onResizeHandleInputBegan,
			})
			else nil,
	})
end

local function createZeroSizeCornerChrome(kind: string, handle, visible: boolean)
	local vector2, udim

	if kind == "TL" then
		vector2 = Vector2.new(0, 0)
		udim = UDim2.fromScale(0, 0)
	elseif kind == "TR" then
		vector2 = Vector2.new(1, 0)
		udim = UDim2.fromScale(1, 0)
	elseif kind == "BL" then
		vector2 = Vector2.new(0, 1)
		udim = UDim2.fromScale(0, 1)
	else
		vector2 = Vector2.new(1, 1)
		udim = UDim2.fromScale(1, 1)
	end

	return React.createElement("Frame", {
		AnchorPoint = vector2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = udim,
		Size = UDim2.fromOffset(0, 0),
		Visible = visible,
		ZIndex = 10,
	}, { Handle = handle })
end

local function TextOverlaySelectionControls(props)
	local preferredInput = Responsive.usePreferredInput()
	local textOverlayPreviewGestures = useTextOverlayPreviewGestures({
		enabled = true,
		selected = true,
		preferredInput = preferredInput,
		containerRef = props.containerRef,
		scale = props.scale,
		rotation = props.rotation,
		onScaleChanged = props.onScaleChanged,
		onRotationChanged = props.onRotationChanged,
	})

	local isPointer = preferredInput == Responsive.Input.Pointer
	local children = {
		HandleTL = createZeroSizeCornerChrome(
			"TL",
			createBorderCornerHandle("TL", textOverlayPreviewGestures.onResizeHandleInputBegan, isPointer),
			props.visible
		),
		HandleTR = createZeroSizeCornerChrome(
			"TR",
			createBorderCornerHandle("TR", textOverlayPreviewGestures.onResizeHandleInputBegan, isPointer),
			props.visible
		),
		HandleBL = createZeroSizeCornerChrome(
			"BL",
			createBorderCornerHandle("BL", textOverlayPreviewGestures.onResizeHandleInputBegan, isPointer),
			props.visible
		),
		HandleBR = createZeroSizeCornerChrome(
			"BR",
			createBorderCornerHandle("BR", textOverlayPreviewGestures.onResizeHandleInputBegan, isPointer),
			props.visible
		),
	}

	if isPointer and props.onRotationChanged ~= nil then
		children.RotateChrome = React.createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -props.borderGap, 0, props.borderGap),
			Size = UDim2.fromOffset(0, 0),
			Visible = props.visible,
			ZIndex = 10,
		}, {
			RotateHandle = React.createElement(View, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				backgroundStyle = { Color3 = color2, Transparency = 0 },
				Position = UDim2.fromOffset(0, -28),
				Size = UDim2.fromOffset(32, 32),
				stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
				tag = "radius-circle",
				ZIndex = 10,
			}, {
				Glyph = React.createElement(Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					name = BuilderIcons.Icon.ArrowSpinClockwise,
					size = Foundation.Enums.IconSize.Small,
					style = style,
				}),
				HitArea = React.createElement("ImageButton", {
					Active = true,
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 11,
					[React.Event.MouseButton1Down] = textOverlayPreviewGestures.onRotateHandleInputBegan,
				}),
			}),
		})
	end

	return React.createElement(React.Fragment, nil, children)
end

return TextOverlaySelectionControls