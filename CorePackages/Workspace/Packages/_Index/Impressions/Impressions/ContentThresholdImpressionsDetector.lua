local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent
local React = require(parent.React)
local useViewportBounds = require(parent.ViewportUtils).useViewportBounds

local function ContentThresholdImpressionsDetector(data)
	local viewportBounds = useViewportBounds()
	local ref = React.useRef({})
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(data.impressionsTag)

	local callback = React.useCallback(
		function()
			local current = data.containerRef.current
			if not current then
				return
			end

			local fullContentHeight = math.floor(data.fullContentHeight)
			if fullContentHeight <= 0 then
				return
			end

			if current.AbsoluteSize.Y == 0 then
				return
			end

			local y = current.AbsolutePosition.Y
			local y2 = y + current.AbsoluteSize.Y
			local viewportBounds2
			if data.viewportBoundsOffset then
				viewportBounds2 = {
					min = viewportBounds.min + data.viewportBoundsOffset.min,
					max = viewportBounds.max + data.viewportBoundsOffset.max,
				}
			else
				viewportBounds2 = viewportBounds
			end

			local y3 = viewportBounds2.max.Y

			if y3 <= 0 then
				return
			end

			local min = math.min(y2, y3)
			local clamped = math.clamp(min - y, 0, fullContentHeight)
			ref2.current = math.max(ref2.current, clamped / fullContentHeight)

			local thresholds = {}
			for k, threshold in data.thresholds do
				if not ref.current[k] and threshold <= ref2.current then
					ref.current[k] = true
					table.insert(thresholds, data.thresholds[k])
				end
			end

			if #thresholds > 0 then
				data.sendImpressions(thresholds)
			end
		end,
		{
			data.containerRef,
			data.fullContentHeight,
			data.thresholds,
			data.viewportBoundsOffset,
			data.sendImpressions,
			viewportBounds,
		}
	)

	local callback2 = React.useCallback(function()
		if ref3.current then
			task.cancel(ref3.current)
		end
		ref3.current = task.delay(0.2, function()
			ref3.current = nil
			callback()
		end)
	end, { callback })

	React.useEffect(function()
		if ref4.current ~= data.impressionsTag then
			ref4.current = data.impressionsTag
			ref.current = {}
			ref2.current = 0
			callback2()
		end
	end, { data.impressionsTag, callback2 })

	React.useEffect(function()
		local current = data.containerRef.current
		if not current then
			return nil
		end

		callback2()

		local absolutePositionChangedConnection = current:GetPropertyChangedSignal("AbsolutePosition")
			:Connect(callback2)
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback2)
		return function()
			if ref3.current then
				task.cancel(ref3.current)
				ref3.current = nil
			end
			absolutePositionChangedConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { data.containerRef, callback2 })

	return nil
end

return ContentThresholdImpressionsDetector