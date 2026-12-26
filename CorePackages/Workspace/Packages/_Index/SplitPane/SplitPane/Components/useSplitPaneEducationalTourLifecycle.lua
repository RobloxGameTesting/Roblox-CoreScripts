local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local AppSplitView = require(parent.AppSplitView)

local getSplitPaneEducationalTourStore = require(script.Parent.Parent.Stores.getSplitPaneEducationalTourStore)
local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)

local FFlagSplitPaneEducationalTourTelemetry = require(script.Parent.Parent.Flags.FFlagSplitPaneEducationalTourTelemetry)

local SplitPaneEducationalTourTelemetry = if FFlagSplitPaneEducationalTourTelemetry
	then require(script.Parent.Parent.Telemetry.SplitPaneEducationalTourTelemetry)
	else nil

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local function useSplitPaneEducationalTourLifecycle(data)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)
	local callback = React.useCallback(function(p)
		ref.current = p
		data.splitPaneStore.setTemporarySupportPaneMode(p)
	end, { data.splitPaneStore })
	local callback2 = React.useCallback(function()
		local current = ref.current
		if current ~= nil and data.splitPaneStore.getTemporarySupportPaneMode(false) == current then
			data.splitPaneStore.setTemporarySupportPaneMode(nil)
		end
		ref.current = nil
	end, { data.splitPaneStore })

	local callback3 = React.useCallback(function()
		local supportPaneMode = data.splitPaneStore.getSupportPaneMode(false)
		local v
		if supportPaneMode == SupportPaneMode.Expanded then
			v = SupportPaneMode.Expanded
		else
			v = SupportPaneMode.Normal
		end
		callback(v)
	end, { data.splitPaneStore, callback })

	React.useEffect(function()
		if data.stepIndex == data.totalSteps then
			callback3()
		end
	end, { data.stepIndex, data.totalSteps, callback3 })

	local ref3 = React.useRef(data.supportPaneMode)

	React.useEffect(function()
		callback(ref3.current)
		return function()
			callback2()
		end
	end, { callback, callback2 })

	React.useEffect(
		function()
			if data.isSupportSurfaceEligible then
				return
			end

			if FFlagSplitPaneEducationalTourTelemetry then
				SplitPaneEducationalTourTelemetry.logInterrupted(data.tourStore.getStepIndex(false), data.totalSteps)
			end
			callback2()
			data.tourStore.reset()
		end,
		{
			data.isSupportSurfaceEligible,
			callback2,
			data.tourStore,
			data.totalSteps,
		}
	)

	local ref4 = React.useRef(data.shouldDefaultToCollapsed)
	React.useEffect(function()
		local current = ref4.current
		ref4.current = data.shouldDefaultToCollapsed
		if current and not data.shouldDefaultToCollapsed then
			callback3()
		end
	end, { data.shouldDefaultToCollapsed, callback3 })

	local endTour = React.useCallback(function()
		local supportPaneMode = data.splitPaneStore.getSupportPaneMode(false)
		if ref2.current and supportPaneMode ~= SupportPaneMode.Collapsed then
			data.splitPaneStore.setSupportPaneMode(
				if supportPaneMode == SupportPaneMode.Expanded then SupportPaneMode.Expanded else SupportPaneMode.Normal
			)
		end
		callback2()
		data.tourStore.discardPendingTour()
	end, { data.splitPaneStore, data.tourStore, callback2 })

	local handleNext = React.useCallback(
		function()
			local stepIndex = data.tourStore.getStepIndex(false)
			if stepIndex == 1 and data.isSupportPaneCollapsed then
				ref2.current = true
				callback(SupportPaneMode.Normal)
			end
			data.tourStore.setStepIndex(stepIndex + 1)
		end,
		{
			data.tourStore,
			data.isSupportPaneCollapsed,
			callback,
		}
	)

	return {
		endTour = endTour,
		handleNext = handleNext,
	}
end

return useSplitPaneEducationalTourLifecycle