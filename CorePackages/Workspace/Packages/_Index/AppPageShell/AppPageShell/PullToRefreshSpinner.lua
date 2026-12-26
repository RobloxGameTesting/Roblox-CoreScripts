local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Otter = require(parent.Otter)
local RobloxAppEvents = require(parent.RobloxAppEvents)
local scrollToTop = require(AppPageShell.scrollToTop)

local View = Foundation.View
local Icon = Foundation.Icon

local FFlagAppPageShellScrollToTopFocus = require(parent.SharedFlags).FFlagAppPageShellScrollToTopFocus

local function PullToRefreshSpinner(props)
	local state, setState = React.useBinding(0)

	local state2, setState2 = React.useBinding(0)

	local state3, setState3 = React.useBinding(0)

	local state4, setState4 = React.useBinding(0)

	local state5, setState5 = React.useState("idle")
	local ref = React.useRef("idle")
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(0)

	local ref4 = React.useRef(nil)
	if ref4.current == nil then
		ref4.current = Otter.createSingleMotor(0)
	end

	React.useEffect(function()
		local current = ref4.current

		local fn = current:onStep(function(p)
			setState2(p)
		end)
		local fn2 = current:onComplete(function()
			if ref.current ~= "tweenBack" then
				return
			end
			ref.current = "idle"
			setState5("idle")
			setState2(0)
		end)

		return function()
			fn()
			fn2()
			current:destroy()
		end
	end, {})

	local callback = React.useCallback(function()
		if not props.onRefresh or ref.current ~= "idle" then
			return
		end

		ref.current = "refreshing"
		setState5("refreshing")

		if ref3.current >= -52 then
			local current = ref4.current
			current:setGoal(Otter.spring(52, {
				dampingRatio = 0.735,
				frequency = 1.95,
			}))
		else
			setState2(52)
		end

		local function onSettled()
			ref.current = "tweenBack"
			setState5("tweenBack")
			setState4(0)

			local current = ref4.current
			current:setGoal(Otter.spring(0, {
				dampingRatio = 0.735,
				frequency = 1.95,
				startingValue = 52,
			}))
		end

		local success, result = pcall(props.onRefresh)
		if not success then
			onSettled()
			return
		end
		if result and typeof(result) == "table" and result.andThen then
			result:finally(onSettled)
		else
			onSettled()
		end
	end, { props.onRefresh })

	React.useEffect(function()
		if not props.appEventName then
			return nil
		end

		local reloadPageConnection = RobloxAppEvents.ReloadPage:connect(function(appEventName)
			if appEventName ~= props.appEventName then
				return
			end
			local current = props.scrollingFrameRef.current
			if not current then
				return
			end
			if current.CanvasPosition.Y ~= 0 then
				if FFlagAppPageShellScrollToTopFocus then
					scrollToTop(current)
				else
					current:ScrollToTop()
				end
			else
				callback()
			end
		end)

		return function()
			reloadPageConnection:disconnect()
		end
	end, { callback, props.appEventName, props.scrollingFrameRef })

	if FFlagAppPageShellScrollToTopFocus then
		React.useEffect(function()
			local statusBarTappedConnection = UserInputService.StatusBarTapped:Connect(function()
				local current = props.scrollingFrameRef.current
				if current then
					scrollToTop(current)
				end
			end)

			return function()
				statusBarTappedConnection:Disconnect()
			end
		end, { props.scrollingFrameRef })
	end

	React.useEffect(function()
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			ref2.current += 1
		end)

		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			if ref2.current > 0 then
				ref2.current -= 1
			end

			if ref2.current > 0 then
				return
			end

			if ref3.current < -52 and ref.current == "idle" then
				callback()
			end
		end)

		return function()
			inputBeganConnection:Disconnect()
			inputEndedConnection:Disconnect()
		end
	end, { callback })

	React.useEffect(function()
		local current = props.scrollingFrameRef and props.scrollingFrameRef.current
		if not current then
			return nil
		end

		local canvasPositionChangedConnection = current:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if not props.onRefresh then
				return
			end
			local y = current.CanvasPosition.Y
			ref3.current = y
			setState(if y < 0 then y else 0)
		end)

		return function()
			canvasPositionChangedConnection:Disconnect()
		end
	end, { props.scrollingFrameRef, props.onRefresh })

	React.useEffect(function()
		if state5 == "idle" then
			return nil
		end

		local elapsed = 0
		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			elapsed += dt
			if ref.current == "refreshing" then
				setState3(elapsed * 540)
			elseif ref.current == "tweenBack" then
				setState4(elapsed)
			end
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { state5 })

	local size = React.useMemo(function()
		return React.joinBindings({ state, state2 }):map(function(yOffsets): UDim2
			local yOffset = yOffsets[1]
			local yOffset2 = yOffsets[2]

			if ref.current == "idle" then
				if ref2.current == 0 or yOffset >= 0 then
					return UDim2.new(1, 0, 0, 0)
				end
				return UDim2.new(1, 0, 0, math.min(52, math.abs(yOffset)))
			elseif ref.current == "refreshing" then
				return UDim2.new(1, 0, 0, math.max(yOffset2, 0))
			end
			return UDim2.new(1, 0, 0, yOffset2)
		end)
	end, {})

	local rotation = React.useMemo(function()
		return React.joinBindings({ state, state3 }):map(function(list)
			local item = list[1]
			local item2 = list[2]

			if ref.current == "idle" then
				if item >= 0 or item <= -52 then
					return 0
				end
				return math.abs(item) * 9.6 - 240
			elseif ref.current == "refreshing" then
				return item2
			end
			return 0
		end)
	end, {})

	local groupTransparency = React.useMemo(function()
		return React.joinBindings({ state, state2, state4 }):map(function(list): number
			local item = list[1]
			local item2 = list[2]
			local item3 = list[3]

			if ref.current == "idle" then
				if ref2.current == 0 or item >= 0 then
					return 1
				end
				if item <= -52 then
					return 0
				end
				return 1 - math.abs(item) * 0.04
			elseif ref.current == "refreshing" then
				if item2 < 52 then
					return math.max(0, 1 - item2 / 52)
				end
				return 0
			end
			return math.min(1, 2 * item3)
		end)
	end, {})

	return React.createElement(View, {
		Size = size,
		GroupTransparency = groupTransparency,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		ZIndex = 2,
	}, {
		Spinner = React.createElement(Icon, {
			name = "two-arrows-spin-clockwise",
			Rotation = rotation,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
		}),
	})
end

return React.memo(PullToRefreshSpinner)