local UserInputService = game:GetService("UserInputService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local StyleTypes = require(parent2.Style.StyleTypes)

local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local ImagesTypes = require(parent2.ImageSet.ImagesTypes)

local function ScrollBar(props)
	local userInteractionEnabled = props.userInteractionEnabled
	local width = props.width
	local anchorPoint = props.anchorPoint
	local position = props.position
	local zIndex = props.zIndex
	local transparency = props.transparency
	local backgroundColor = props.backgroundColor
	local paddingStartEnd = props.paddingStartEnd

	local handleWidth = props.handleWidth
	local handleColor = props.handleColor
	local handleCornerRadius = props.handleCornerRadius
	local handleIcon = props.handleIcon
	local handleIconSize = props.handleIconSize
	local handleIconColor = props.handleIconColor
	local onDragging = props.onDragging

	local viewSize = props.viewSize
	local canvasSize = props.canvasSize
	local canvasPosition = props.canvasPosition

	local state, setState = React.useState(false)
	local state2, setState2 = React.useBinding(0)
	local state3, setState3 = React.useState(false)
	local ref = React.useRef(0)
	local ref2 = React.useRef(0)

	local callback = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.Y)
	end, { setState2 })

	local callback2 = React.useCallback(function(guiObject)
		local parent = guiObject.Parent
		if parent ~= nil and math.ceil(guiObject.AbsoluteSize.Y) < parent.AbsoluteSize.Y then
			setState(true)
		else
			setState(false)
		end
	end, { setState })

	local size = React.useMemo(function()
		return React.joinBindings({
			viewSize = viewSize,
			canvasSize = canvasSize,
		}):map(function(value): UDim2
			local y = value.viewSize.Y
			local y2 = value.canvasSize.Y
			local yScale = math.clamp(y / y2, 0, 1)
			return UDim2.new(0, handleWidth, yScale, 0)
		end)
	end, { handleWidth, viewSize, canvasSize })

	local position2 = React.useMemo(function()
		return React.joinBindings({
			canvasPosition = canvasPosition,
			canvasSize = canvasSize,
		}):map(function(value): UDim2
			local y = value.canvasPosition.Y
			local y2 = value.canvasSize.Y
			return UDim2.fromScale(0.5, y / y2)
		end)
	end, { canvasSize, canvasPosition })

	local callback3 = React.useCallback(function(_, input)
		if not state or not userInteractionEnabled or state3 then
			return
		end

		if input and input.UserInputType == Enum.UserInputType.MouseButton1 then
			ref.current = input.Position.Y
			ref2.current = canvasPosition:getValue().Y

			setState3(true)
		end
	end, {
		state,
		userInteractionEnabled,
		state3,
		ref,
		ref2,
		canvasPosition,
		setState3,
	})

	local callback4 = React.useCallback(function(input)
		if not userInteractionEnabled or not state3 then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		local y = input.Position.Y - ref.current
		local difference = state2:getValue() - paddingStartEnd
		local ratio = y / difference

		local y2 = viewSize:getValue().Y
		local current = ref2.current
		local y3 = canvasSize:getValue().Y
		local clamped = math.clamp(current + ratio * y3, 0, y3 - y2)

		onDragging(clamped)
	end, {
		userInteractionEnabled,
		state3,
		ref,
		state2,
		paddingStartEnd,
		viewSize,
		ref2,
		canvasSize,
		onDragging,
	})

	local callback5 = React.useCallback(function(input)
		if not userInteractionEnabled or not state3 then
			return
		end

		if input and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		setState3(false)
	end, { userInteractionEnabled, state3, setState3 })

	React.useEffect(function()
		if not state or not state3 then
			return function() end
		end

		local inputChangedConnection = UserInputService.InputChanged:Connect(callback4)
		local inputEndedConnection = UserInputService.InputEnded:Connect(callback5)
		local windowFocusReleasedConnection = UserInputService.WindowFocusReleased:Connect(callback5)

		return function()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()
		end
	end, { state, state3, callback4, callback5 })

	local groupTransparency = transparency
	if not state then
		groupTransparency = 1
	elseif state3 then
		groupTransparency = 0
	end

	return React.createElement("CanvasGroup", {
		Selectable = false,
		Size = UDim2.new(0, width, 1, 0),
		AnchorPoint = anchorPoint,
		Position = position,
		GroupTransparency = groupTransparency,
		BackgroundColor3 = if backgroundColor then backgroundColor.Color else nil,
		BackgroundTransparency = if backgroundColor then backgroundColor.Transparency else 1,
		BorderSizePixel = 0,
		ZIndex = zIndex,
	}, {
		Padding = if paddingStartEnd
			then React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, paddingStartEnd),
				PaddingBottom = UDim.new(0, paddingStartEnd),
			})
			else nil,

		Track = React.createElement("Frame", {
			Selectable = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			[React.Change.AbsoluteSize] = callback,
		}, {
			TrackUICorner = if handleCornerRadius
				then React.createElement("UICorner", {
					CornerRadius = UDim.new(0, handleCornerRadius),
				})
				else nil,

			Handle = React.createElement("Frame", {
				Active = state and userInteractionEnabled,
				Selectable = false,
				Size = size,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = position2,
				BackgroundColor3 = if handleColor then handleColor.Color else nil,
				BackgroundTransparency = if handleColor then handleColor.Transparency else 0,
				BorderSizePixel = 0,
				[React.Change.AbsoluteSize] = callback2,
				[React.Event.InputBegan] = callback3,
			}, {
				HandleUICorner = if handleCornerRadius
					then React.createElement("UICorner", {
						CornerRadius = UDim.new(0, handleCornerRadius),
					})
					else nil,

				Icon = if handleIcon
					then React.createElement(ImageSetComponent.Label, {
						Selectable = false,
						Size = UDim2.fromOffset(handleIconSize, handleIconSize),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Image = handleIcon,
						ImageColor3 = if handleIconColor then handleIconColor.Color else nil,
						ImageTransparency = if handleIconColor then handleIconColor.Transparency else nil,
						BackgroundTransparency = 1,
					})
					else nil,
			}),
		}),
	})
end

return ScrollBar