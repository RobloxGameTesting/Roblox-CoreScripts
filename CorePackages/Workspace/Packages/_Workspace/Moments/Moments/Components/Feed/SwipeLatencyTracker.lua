local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local MomentsCommon = require(parent.MomentsCommon)

local FeedTypes = require(script.Parent.FeedTypes)
local useSwipeLatency = require(script.Parent.useSwipeLatency)
local VerticalPager = require(Moments.Components.VerticalPager)

local MediaPreloadProvider = MomentsCommon.Media.MediaPreloadProvider

local function SwipeLatencyTracker(data)
	local pager = data.pager
	local mediaControllerProvider = MediaPreloadProvider.useMediaControllerProvider()

	local fn = React.useMemo(function()
		return function(p, p2)
			if mediaControllerProvider == nil then
				return nil
			end
			if p2 == nil or p2.kind ~= "moment" then
				return nil
			end
			local momentId = p2.moment.momentId
			return mediaControllerProvider.getControllerMap(p)[momentId]
		end
	end, { mediaControllerProvider })

	local fn2 = React.useMemo(function()
		return function(p, p2): boolean
			local result = fn(p, p2)
			if result == nil then
				return false
			end
			local isVideo = p2 ~= nil
				and p2.kind == "moment"
				and p2.moment.metadata.captureType == Enum.CaptureType.Video
			if isVideo then
				return result.getPosition(p) > 0
			end
			return result.getState(p).readiness == "Ready"
		end
	end, { fn })

	local getHasPresentedFrame = React.useMemo(function()
		return function(p)
			return fn2(p, pager.getCurrentItem(p))
		end
	end, { pager, fn2 })

	local getTargetHasPresentedFrame = React.useCallback(function(p)
		return fn2(false, p)
	end, { fn2 })

	local getCaptureType = React.useCallback(function(p): string
		if p == nil or p.kind ~= "moment" then
			return "unknown"
		end
		local captureType = p.moment.metadata.captureType

		if captureType == Enum.CaptureType.Video then
			return "video"
		elseif captureType == Enum.CaptureType.Screenshot then
			return "screenshot"
		end
		return "unknown"
	end, {})

	local getIsSettled = React.useMemo(function()
		return function(p): boolean
			local current = data.controllerRef.current
			if current == nil then
				return true
			end
			return current.getScrollState(p) == "Idle"
		end
	end, { data.controllerRef })

	local current = useSwipeLatency({
		getIsSettled = getIsSettled,
		getHasPresentedFrame = getHasPresentedFrame,
		getTargetHasPresentedFrame = getTargetHasPresentedFrame,
		getCaptureType = getCaptureType,
	})

	React.useEffect(function()
		data.onTargetCommittedRef.current = current
		return function()
			if data.onTargetCommittedRef.current == current then
				data.onTargetCommittedRef.current = nil
			end
		end
	end, { data.onTargetCommittedRef, current })

	return nil
end

return SwipeLatencyTracker