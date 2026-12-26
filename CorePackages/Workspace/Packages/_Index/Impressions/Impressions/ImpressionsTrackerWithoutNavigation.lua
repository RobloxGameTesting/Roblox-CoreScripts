local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent
local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal
local ImpressionsDetector = require(script.Parent.ImpressionsDetector)
local ImpressionDetectorWithoutNavigation = require(script.Parent.ImpressionDetectorWithoutNavigation)
local ImpressionsVisualizer = require(script.Parent.ImpressionsVisualizer)
local SharedFlags = require(parent.SharedFlags)

local defineFastFlag = game:DefineFastFlag("LuaAppFixImpressionsHookDependencies", false)

local FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions
local FFlagLuaAppSduiGameDwell = SharedFlags.FFlagLuaAppSduiGameDwell

local function ImpressionsTrackerWithoutNavigation(props)
	local ref = React.useRef({})
	local ref2 = React.useRef(Signal.new())

	local ref3 = React.useRef(nil)
	if ref3.current == nil then
		ref3.current = ImpressionsVisualizer.new(props.impressionsTag)
	end
	assert(ref3.current, "impressionsVisualizer should always be truthy; check needed for lint")
	local state, setState = React.useState({})
	local state2, setState2 = React.useState(props.dataUpdatedTimestamp)

	local ref4 = React.useRef(props.impressionsTag)
	local viewPortBounds = props.viewPortBounds

	React.useEffect(function()
		if ref4.current ~= props.impressionsTag then
			ref4.current = props.impressionsTag
			setState2(props.dataUpdatedTimestamp)
			ref.current = {}
			ref3.current:onClearAllImpressions()
			ref3.current:setImpressionsTag(props.impressionsTag)
			ref2.current:fire()
		end
	end, {
		props.impressionsTag,
		if defineFastFlag then props.dataUpdatedTimestamp else nil,
	})

	React.useEffect(function()
		ref2.current:fire()
		local scrollViewPositionChangedSignalConnection
		if props.scrollViewPositionChangedSignal then
			scrollViewPositionChangedSignalConnection = props.scrollViewPositionChangedSignal:connect(function()
				ref2.current:fire()
			end)
		end

		return function()
			if scrollViewPositionChangedSignalConnection ~= nil then
				scrollViewPositionChangedSignalConnection:disconnect()
			end
		end
	end, { props.scrollViewPositionChangedSignal })

	React.useEffect(
		function()
			if props.pageContext and props.routeName == props.pageContext then
				ref2.current:fire()
				if props.dataUpdatedTimestamp ~= state2 then
					setState2(props.dataUpdatedTimestamp)
					ref.current = {}
					ref3.current:onClearAllImpressions()
				end
			end
		end,
		{
			props.routeName,
			props.pageContext,
			props.dataUpdatedTimestamp,
			state2,
			viewPortBounds,
		}
	)

	React.useEffect(function()
		if state ~= nil and #state > 0 then
			props.sendImpressions(state)
			ref3.current:onSendImpressions(state)
			setState({})
		end
	end, {
		state,
		if defineFastFlag then props.sendImpressions else nil,
	})

	React.useEffect(function()
		return function()
			ref3.current:destroy()
		end
	end, {})

	local filterImpressionFunc = React.useCallback(function(key): boolean
		if ref.current[key] ~= nil then
			return false
		end

		ref.current[key] = true
		return true
	end, {})

	local onImpressionsDetected = React.useCallback(function(list)
		if not list or #list == 0 then
			return
		end

		setState(list)
	end, {})

	local v = if props.pageContext then ImpressionsDetector else ImpressionDetectorWithoutNavigation

	return React.createElement(v, {
		parentRef = props.parentRef,
		visibilityObserver = if FFlagLuaAppSduiGameDwell then props.visibilityObserver else nil,
		viewPortBounds = viewPortBounds,
		viewPortFillBounds =
			if FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions then props.viewPortFillBounds else nil,

		onRequestImpressionsSignal = ref2.current,
		filterImpressionFunc = filterImpressionFunc,
		onImpressionsDetected = onImpressionsDetected,
		impressionsTag = props.impressionsTag,
	})
end

return ImpressionsTrackerWithoutNavigation