local UserInputService = game:GetService("UserInputService")

local AppSplitView = script:FindFirstAncestor("AppSplitView")
local parent = AppSplitView.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local function VisualPaneResizer(props)
	local tokens = useTokens()
	local name = props.Name or "PaneResizer"
	local lineTopInset = props.lineTopInset or 0

	return React.createElement("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Position = props.position,
		Size = UDim2.new(0, props.hitWidth, 1, 0),
		ZIndex = props.ZIndex,
	}, {
		Line = React.createElement("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, lineTopInset),
			Size = UDim2.new(0, 1, 1, -lineTopInset),
			BackgroundColor3 = tokens.Color.Stroke.Emphasis.Color3,
			BackgroundTransparency = tokens.Color.Stroke.Emphasis.Transparency,
			BorderSizePixel = 0,
			Active = false,
		}),
	})
end

local function InteractivePaneResizer(props)
	local tokens = useTokens()
	local name = props.Name or "PaneResizer"
	local lineTopInset = props.lineTopInset or 0

	local state, setState = React.useBinding(false)

	local ref = React.useRef(props.onDrag)
	local ref2 = React.useRef(props.onDragStart)
	local ref3 = React.useRef(props.onDragEnd)
	ref.current = props.onDrag
	ref2.current = props.onDragStart
	ref3.current = props.onDragEnd

	local ref4 = React.useRef(false)
	local ref5 = React.useRef(false)
	local callback = React.useCallback(function()
		setState(ref4.current or ref5.current)
	end, {})

	local callback2 = React.useCallback(function(_, input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end

		local position = input.Position
		ref4.current = true
		callback()
		if ref2.current then
			ref2.current()
		end

		local changedConnection

		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseMovement
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end
			if ref.current then
				local offset = input.Position - position
				position = input.Position
				ref.current(Vector2.new(offset.X, offset.Y))
			end
		end)

		changedConnection = input.Changed:Connect(function(kind: string)
			if kind == "UserInputState" and input.UserInputState == Enum.UserInputState.End then
				if inputChangedConnection then
					inputChangedConnection:Disconnect()
				end
				if changedConnection then
					changedConnection:Disconnect()
				end
				ref4.current = false
				callback()
				if ref3.current then
					ref3.current()
				end
			end
		end)
	end, { callback })

	local callback3 = React.useCallback(function(_, _)
		ref5.current = true
		callback()
	end, { callback })
	local callback4 = React.useCallback(function(_, _)
		ref5.current = false
		callback()
	end, { callback })

	local backgroundColor = state:map(function(value)
		return if value then tokens.Color.System.Emphasis.Color3 else tokens.Color.Stroke.Emphasis.Color3
	end)
	local backgroundTransparency = state:map(function(value)
		return if value then tokens.Color.System.Emphasis.Transparency else tokens.Color.Stroke.Emphasis.Transparency
	end)

	return React.createElement("TextButton", {
		Name = name,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
		Position = props.position,
		Size = UDim2.new(0, props.hitWidth, 1, 0),
		ZIndex = props.ZIndex,
		[React.Event.InputBegan] = callback2,
		[React.Event.MouseEnter] = callback3,
		[React.Event.MouseLeave] = callback4,
	}, {
		Line = React.createElement("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, lineTopInset),
			Size = UDim2.new(0, 1, 1, -lineTopInset),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = backgroundTransparency,
			BorderSizePixel = 0,
			Active = false,
		}),
	})
end

local function PaneResizer(props)
	if props.interactive == false then
		return React.createElement(VisualPaneResizer, props)
	end
	return React.createElement(InteractivePaneResizer, props)
end

return React.memo(PaneResizer)