local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local createCommentsRecommendationSession = require(script.Parent.Parent.createCommentsRecommendationSession)
local CommentsSheetSnapPoints = require(script.Parent.CommentsSheetSnapPoints)
local getCommentsVideoLift = require(script.Parent.getCommentsVideoLift)

local createCommentsAnalyticsSession = require(script.Parent.Parent.createCommentsAnalyticsSession)

local function createCommentsSheetStore()
	local signal, fn = Signals.createSignal(false)

	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal(0)

	local signal4, fn4 = Signals.createSignal(true)

	local signal5, setVideoLift = Signals.createSignal(nil)
	local signal6, fn5 = Signals.createSignal(false)
	local v
	local v2
	local v3

	local function open(p: string, p2, p3, p4)
		if FFlagMomentsComments then
			if v2 ~= nil then
				v2.finishView("replaced")
			end
			v2 = p3
			if v2 ~= nil then
				v2.open()
			end
		end
		if FFlagMomentsComments then
			if v ~= nil then
				v.finishView()
			end
			v = p2
		end
		v3 = p4
		fn2(p)
		fn3(signal3(false) + 1)
		fn4(true)
		setVideoLift(nil)
		fn5(false)
		fn(true)
	end

	local function close(value: string?)
		if FFlagMomentsComments and v2 ~= nil then
			v2.finishView(value or "closed")
		end
		if FFlagMomentsComments and v ~= nil then
			v.finishView()
		end
		v3 = nil

		fn5(false)
		fn(false)
	end

	local function reset()
		if FFlagMomentsComments and v2 ~= nil then
			v2.cancel()
			v2 = nil
		end
		if FFlagMomentsComments and v ~= nil then
			v.cancel()
			v = nil
		end
		v3 = nil
		fn(false)
		fn2(nil)
		fn3(signal3(false) + 1)
		fn4(true)
		setVideoLift(nil)
		fn5(false)
	end

	local function setSnapPointIndex(snapPointIndex: number)
		fn4(snapPointIndex == #CommentsSheetSnapPoints)
		fn5(snapPointIndex == #CommentsSheetSnapPoints)
	end

	return {
		getIsOpen = signal,
		getFeedItemId = signal2,
		getOpenSessionId = signal3,
		getIsListScrollingEnabled = signal4,
		getVideoLift = signal5,
		getIsExpanded = signal6,
		getRecommendationSession = function(p: string, p2: number)
			if signal2(false) == p and signal3(false) == p2 then
				return v
			end
			return nil
		end,
		getAnalyticsSession = function(p: string, p2: number)
			if signal2(false) == p and signal3(false) == p2 then
				return v2
			end
			return nil
		end,
		getTarget = function(p: string, p2: number)
			if signal2(false) == p and signal3(false) == p2 then
				return v3
			end
			return nil
		end,
		open = open,
		close = close,
		reset = reset,
		setSnapPointIndex = setSnapPointIndex,
		setVideoLift = setVideoLift,
	}
end

return createCommentsSheetStore