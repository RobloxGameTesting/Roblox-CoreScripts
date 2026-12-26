local parent = script:FindFirstAncestor("AvatarWorkshop").Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local SkinColorSliderUtils = require(script.Parent.SkinColorSliderUtils)
local getGuiInputPosition = require(script.Parent.getGuiInputPosition)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(49, 44, 37)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(78, 55, 49)),
})

local function SkinColorSlider(props)
	local tokens = useTokens()
	local propsColorSequence = props.colorSequence or colorSequence
	local ref = React.useRef(nil)
	local ref2 = React.useRef(props.value)

	ref2.current = props.value

	local value = math.clamp(props.value, 0, 1)
	local backgroundColor = SkinColorSliderUtils.colorAt(propsColorSequence, value)
	local size_1200 = tokens.Size.Size_1200
	local size_800 = tokens.Size.Size_800
	local color3 = tokens.Color.Extended.White.White_100.Color3

	local callback = React.useCallback(function(vector2: Vector2)
		local current = ref.current
		if current == nil then
			return
		end

		local x = getGuiInputPosition(vector2, current).X
		local current2 = SkinColorSliderUtils.valueFromAbsoluteX(x, current)
		if current2 ~= ref2.current then
			props.onValueChanged(current2)
		end
	end, { props.onValueChanged })

	local callback2 = React.useCallback(function(_, vector2: Vector2)
		callback(vector2)
	end, { callback })

	local callback3 = React.useCallback(function(_, vector2: Vector2)
		callback(vector2)
	end, { callback })

	local callback4 = React.useCallback(function()
		if props.onDragEnded then
			props.onDragEnded(ref2.current)
		end
	end, { props.onDragEnded })

	local onStateChanged = React.useCallback(function() end, {})

	return React.createElement(View, {
		tag = "size-full-1200",
		LayoutOrder = props.LayoutOrder,
		stateLayer = { affordance = StateLayerAffordance.None },
		onStateChanged = onStateChanged,
		ref = ref,
	}, {
		DragDetector = React.createElement("UIDragDetector", {
			DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
			[React.Event.DragStart] = callback2,
			[React.Event.DragContinue] = callback3,
			[React.Event.DragEnd] = callback4,
		}),

		VisualTrack = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, size_800),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color3,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Gradient = React.createElement("UIGradient", { Color = propsColorSequence }),
		}),

		Knob = React.createElement("Frame", {
			Size = UDim2.fromOffset(size_1200, size_1200),
			AnchorPoint = Vector2.new(value, 0.5),
			Position = UDim2.fromScale(value, 0.5),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			Stroke = React.createElement("UIStroke", {
				Color = color3,
				Thickness = 4,
				BorderStrokePosition = Enum.BorderStrokePosition.Center,
			}),
		}),
	})
end

return SkinColorSlider