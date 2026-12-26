local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent
local React = require(parent.React)
local useViewportBounds = require(parent.ViewportUtils).useViewportBounds

local function ViewportVisibilityImpressionsDetector(data)
	local viewportBounds = useViewportBounds()
	local threshold = data.threshold or 0.5
	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	local callback = React.useCallback(function()
		if ref.current then
			return
		end

		local current = data.targetRef.current
		if not current or not current.Visible or current.AbsoluteSize.X == 0 or current.AbsoluteSize.Y == 0 then
			return
		end

		local x = current.AbsolutePosition.X
		local x2 = x + current.AbsoluteSize.X
		local clamped = math.max(0, math.min(x2, viewportBounds.max.X) - math.max(x, viewportBounds.min.X))
		if clamped <= 0 then
			return
		end

		local y = current.AbsolutePosition.Y
		local y2 = y + current.AbsoluteSize.Y
		local clamped2 = math.max(0, math.min(y2, viewportBounds.max.Y) - math.max(y, viewportBounds.min.Y))

		if clamped2 / current.AbsoluteSize.Y >= threshold then
			ref.current = true
			data.onImpression()
		end
	end, { data.targetRef, data.onImpression, threshold, viewportBounds })

	local callback2 = React.useCallback(function()
		if ref2.current then
			task.cancel(ref2.current)
		end
		ref2.current = task.delay(0.2, function()
			ref2.current = nil
			callback()
		end)
	end, { callback })

	React.useEffect(function()
		local current = data.targetRef.current
		if not current then
			return nil
		end

		callback2()

		local absolutePositionChangedConnection = current:GetPropertyChangedSignal("AbsolutePosition")
			:Connect(callback2)
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback2)
		local visibleChangedConnection = current:GetPropertyChangedSignal("Visible"):Connect(callback2)
		return function()
			if ref2.current then
				task.cancel(ref2.current)
				ref2.current = nil
			end
			absolutePositionChangedConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
			visibleChangedConnection:Disconnect()
		end
	end, { data.targetRef, callback2 })

	return nil
end

return ViewportVisibilityImpressionsDetector