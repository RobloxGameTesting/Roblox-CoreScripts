local Graphing = script:FindFirstAncestor("Graphing")
local parent = Graphing.Parent
local React = require(parent.React)

local Types = require(Graphing.Types)
local CanvasContext = require(Graphing.CanvasContext)
local MathUtil = require(Graphing.Util.MathUtil)

function InputDetector(props)
	local canvas = React.useContext(CanvasContext)

	local inflate = props.Inflate or 0

	local state, setState = React.useState(false)
	local _, setState2 = React.useState(false)
	local state2, setState3 = React.useState(false)
	local state3, setState4 = React.useState(false)
	local state4, setState5 = React.useState(Vector2.zero)

	local callback = React.useCallback(function(vector: Vector2): Vector2
		local x = vector.X
		local y = vector.Y
		if props.XSnap then
			x = MathUtil.roundToNearest(x, props.XSnap)
		end
		if props.YSnap then
			y = MathUtil.roundToNearest(y, props.YSnap)
		end
		return Vector2.new(x, y)
	end, { props.XSnap, props.YSnap })

	local callback2 = React.useCallback(
		function(_, input)
			local result = callback(canvas.mouseToPlot(input.Position))

			if input.UserInputType == Enum.UserInputType.MouseMovement then
				setState(true)

				if props.OnHoverStart then
					props.OnHoverStart(canvas.mouseToPlot(input.Position), input)
				end
			elseif
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				setState3(false)

				if props.OnPress then
					props.OnPress(result, input)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				setState4(false)

				if props.OnRightPress then
					props.OnRightPress(result, input)
				end
			end
		end,
		{
			setState,
			setState3,
			setState4,
			canvas,
			props.OnHoverStart,
			props.OnPress,
			props.OnRightPress,
			callback,
		}
	)

	local callback3 = React.useCallback(function(_, input)
		if props.OnHoverMoved and state and input.UserInputType == Enum.UserInputType.MouseMovement then
			props.OnHoverMoved(callback(canvas.mouseToPlot(input.Position)), input)
		elseif props.OnScroll and input.UserInputType == Enum.UserInputType.MouseWheel then
			props.OnScroll(input.Position.Z, input)
		end
	end, { state, canvas, props.OnHoverMoved, props.OnScroll, callback })

	local callback4 = React.useCallback(
		function(_, input)
			local result = callback(canvas.mouseToPlot(input.Position))

			if input.UserInputType == Enum.UserInputType.MouseMovement then
				setState(false)

				if props.OnHoverEnded then
					props.OnHoverEnded(result, input)
				end
			elseif
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				if props.OnRelease then
					props.OnRelease(result, input)
				end
				if props.OnClick and state and not state2 then
					props.OnClick(result, input)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				if props.OnRightRelease then
					props.OnRightRelease(result, input)
				end
				if props.OnRightClick and state and not state3 then
					props.OnRightClick(result, input)
				end
			end
		end,
		{
			setState,
			state,
			state2,
			state3,
			canvas,
			props.OnHoverEnded,
			props.OnClick,
			props.OnRightClick,
			props.OnRelease,
			props.OnRightRelease,
			callback,
		}
	)

	local callback5 = React.useCallback(
		function(p, vector2: Vector2)
			setState2(true)

			local position = Vector2.zero
			local parent = if p.Parent then p.Parent.Parent else nil
			if parent and parent:IsA("GuiObject") then
				local anchorPoint = props.AnchorPoint or parent.AnchorPoint
				position = parent.AbsolutePosition + parent.AbsoluteSize * anchorPoint
			end

			local v = canvas.absToView(vector2) - canvas.absToView(position)
			if props.TreatMouseAsAnchor then
				v = Vector2.zero
			end
			setState5(v)

			if props.OnDragStart then
				local vector = canvas.absToView(vector2) - v
				vector = Vector2.new(math.clamp(vector.X, 0, 1), math.clamp(vector.Y, 0, 1))
				props.OnDragStart(callback(canvas.viewToPlot(vector)), vector2)
			end
		end,
		{
			canvas,
			setState5,
			setState2,
			props.OnDragStart,
			props.AnchorPoint,
			props.TreatMouseAsAnchor,
			callback,
		}
	)

	local callback6 = React.useCallback(function(_, vector2: Vector2)
		setState3(true)
		setState4(true)

		if props.OnDragMoved then
			local vector = canvas.absToView(vector2) - state4
			vector = Vector2.new(math.clamp(vector.X, 0, 1), math.clamp(vector.Y, 0, 1))
			props.OnDragMoved(callback(canvas.viewToPlot(vector)), vector2)
		end
	end, { canvas, setState3, setState4, state4, props.OnDragMoved, callback })

	local callback7 = React.useCallback(function(_, vector2: Vector2)
		setState2(false)

		if props.OnDragEnded then
			local vector = canvas.absToView(vector2) - state4
			vector = Vector2.new(math.clamp(vector.X, 0, 1), math.clamp(vector.Y, 0, 1))
			props.OnDragEnded(callback(canvas.viewToPlot(vector)), vector2)
		end
	end, { canvas, setState2, props.OnDragEnded, state4, callback })

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, inflate * 2, 1, inflate * 2),
		BackgroundTransparency = if props.DebugColor3 ~= nil then 0 else 1,
		BackgroundColor3 = props.DebugColor3,
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
		[React.Event.InputBegan] = callback2,
		[React.Event.InputChanged] = callback3,
		[React.Event.InputEnded] = callback4,
	}, {
		DragDetector = React.createElement("UIDragDetector", {
			DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
			ReferenceUIInstance = canvas.getViewport(),
			[React.Event.DragStart] = callback5,
			[React.Event.DragContinue] = callback6,
			[React.Event.DragEnd] = callback7,
		}),
	})
end

return InputDetector