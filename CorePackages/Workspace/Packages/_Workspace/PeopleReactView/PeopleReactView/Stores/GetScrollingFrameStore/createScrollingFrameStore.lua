local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Signals = require(parent.Signals)

local function createScrollingFrameStore()
	local signal, fn = Signals.createSignal(0)
	local signal2, fn2 = Signals.createSignal(0)
	local signal3, fn3 = Signals.createSignal(0)
	local signal4, setCanvasPositionYOffset = Signals.createSignal(0)

	local computed = Signals.createComputed(function(p)
		return signal3(p) + signal4(p)
	end)

	local absolutePositionChangedConnection
	local absoluteSizeChangedConnection
	local canvasPositionChangedConnection

	local function setScrollingFrame(scrollingFrame)
		if absolutePositionChangedConnection then
			absolutePositionChangedConnection:Disconnect()
		end
		if absoluteSizeChangedConnection then
			absoluteSizeChangedConnection:Disconnect()
		end
		if canvasPositionChangedConnection then
			canvasPositionChangedConnection:Disconnect()
		end

		fn(scrollingFrame.AbsolutePosition.Y)
		fn2(scrollingFrame.AbsoluteSize.Y)
		fn3(scrollingFrame.CanvasPosition.Y)

		absolutePositionChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsolutePosition")
			:Connect(function()
				fn(scrollingFrame.AbsolutePosition.Y)
			end)

		absoluteSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			fn2(scrollingFrame.AbsoluteSize.Y)
		end)

		canvasPositionChangedConnection = scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			fn3(scrollingFrame.CanvasPosition.Y)
		end)
	end

	local function cleanUp()
		if absolutePositionChangedConnection then
			absolutePositionChangedConnection:Disconnect()
		end
		if absoluteSizeChangedConnection then
			absoluteSizeChangedConnection:Disconnect()
		end
		if canvasPositionChangedConnection then
			canvasPositionChangedConnection:Disconnect()
		end
	end

	return {
		getAbsolutePositionY = signal,
		getAbsoluteSizeY = signal2,
		getCanvasPositionY = computed,
		setScrollingFrame = setScrollingFrame,
		setCanvasPositionYOffset = setCanvasPositionYOffset,
		cleanUp = cleanUp,
	}
end

return createScrollingFrameStore