local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local IntervalPerformanceTracker = require(parent.IntervalPerformanceTracker)

local isEndReached = require(AppPageShell.isEndReached)
local FFlagAppPageShellScrollTelemetry = require(parent.SharedFlags).FFlagAppPageShellScrollTelemetry

local function createPageScrollStore(debugName: string?)
	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(0)
	local signal3, setViewportHeight = Signals.createSignal(0)
	local signal4, setContentHeight = Signals.createSignal(0)
	local signal5, setEndReachedThreshold = Signals.createSignal(nil)

	local computed = Signals.createComputed(function(p)
		return isEndReached(signal2(p), signal3(p), signal4(p), signal5(p))
	end)

	local scrollIntervalPerformanceTracker

	local function rebindTracker(scrollingFrame)
		if scrollIntervalPerformanceTracker then
			scrollIntervalPerformanceTracker.cleanup()
			scrollIntervalPerformanceTracker = nil
		end
		if debugName and scrollingFrame then
			scrollIntervalPerformanceTracker = IntervalPerformanceTracker.createScrollIntervalPerformanceTracker(
				debugName,
				scrollingFrame,
				nil,
				{ scrollOptions = { debugName = debugName } }
			)
		end
	end

	local function setCanvasPosition(y: number) -- 1 equivalent call inferred from this helper
		fn2(y)
		if FFlagAppPageShellScrollTelemetry and scrollIntervalPerformanceTracker then
			scrollIntervalPerformanceTracker.onScrollTick()
		end
	end
	local function setCanvasPositionFromScrollingFrame(scrollingFrame) -- 1 equivalent call inferred from this helper
		setCanvasPosition(scrollingFrame.CanvasPosition.Y) -- inferred equivalent call
	end
	local function setViewportHeightFromScrollingFrame(viewportHeightFromScrollingFrame) -- 1 equivalent call inferred from this helper
		setViewportHeight(viewportHeightFromScrollingFrame.AbsoluteWindowSize.Y)
	end
	local function setContentHeightFromScrollingFrame(contentHeightFromScrollingFrame) -- 1 equivalent call inferred from this helper
		setContentHeight(contentHeightFromScrollingFrame.AbsoluteCanvasSize.Y)
	end

	local function writeExtents(scrollingFrame) -- 2 equivalent calls inferred from this helper
		setViewportHeightFromScrollingFrame(scrollingFrame) -- inferred equivalent call
		setContentHeightFromScrollingFrame(scrollingFrame) -- inferred equivalent call
	end
	local function setExtentsFromScrollingFrame(extentsFromScrollingFrame)
		SignalsExperimental.batch(function()
			writeExtents(extentsFromScrollingFrame) -- inferred equivalent call
		end)
	end

	return {
		getScrollingFrame = signal,
		setScrollingFrame = function(scrollingFrame)
			if FFlagAppPageShellScrollTelemetry and scrollingFrame ~= signal(false) then
				rebindTracker(scrollingFrame)
			end

			fn(scrollingFrame)
			if scrollingFrame ~= nil then
				SignalsExperimental.batch(function()
					setCanvasPositionFromScrollingFrame(scrollingFrame) -- inferred equivalent call
					writeExtents(scrollingFrame) -- inferred equivalent call
				end)
			end
		end,

		getCanvasPosition = signal2,
		getViewportHeight = signal3,
		getContentHeight = signal4,
		setCanvasPosition = setCanvasPosition,
		setViewportHeight = setViewportHeight,
		setContentHeight = setContentHeight,
		setCanvasPositionFromScrollingFrame = setCanvasPositionFromScrollingFrame,
		setViewportHeightFromScrollingFrame = setViewportHeightFromScrollingFrame,
		setContentHeightFromScrollingFrame = setContentHeightFromScrollingFrame,
		setExtentsFromScrollingFrame = setExtentsFromScrollingFrame,
		getIsEndReached = computed,
		setEndReachedThreshold = setEndReachedThreshold,
	}
end

return createPageScrollStore