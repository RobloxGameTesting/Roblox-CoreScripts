local Impressions = script:FindFirstAncestor("Impressions")
local parent = Impressions.Parent
local React = require(parent.React)
local ImpressionsTracker = require(script.Parent.ImpressionsTracker)
local ImpressionsTrackerWithoutNavigation = require(script.Parent.ImpressionsTrackerWithoutNavigation)
local useNavigation = require(parent.Navigation).useNavigation
local useViewportBounds = require(parent.ViewportUtils).useViewportBounds
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)
local GetShortcutBarStatusStore = require(parent.AppShortcutBarStore).GetShortcutBarStatusStore

local FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions = SharedFlags.FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions
local FFlagLuaAppRespectClipAncestorImpressions = SharedFlags.FFlagLuaAppRespectClipAncestorImpressions
local FFlagUnifyShortcutBarFixImpressions = SharedFlags.FFlagUnifyShortcutBarFixImpressions
local FFlagOptionalNavigation = SharedFlags.FFlagOptionalNavigation
local FFlagLuaAppSduiGameDwell = SharedFlags.FFlagLuaAppSduiGameDwell

local function FrameBoundsImpressionsTracker(props)
	local navigation = if FFlagOptionalNavigation then useNavigation() else nil

	local signalState
	if FFlagUnifyShortcutBarFixImpressions then
		signalState = SignalsReact.useSignalState(GetShortcutBarStatusStore(false).getShortcutBarReservedHeight)
	end

	local viewPortBounds
	local v
	if FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions then
		viewPortBounds, v = useViewportBounds(
			props.parentRef,
			nil,
			if FFlagLuaAppRespectClipAncestorImpressions then props.respectClipAncestors else nil,
			if FFlagUnifyShortcutBarFixImpressions then signalState else nil
		)
	else
		viewPortBounds = useViewportBounds(
			props.parentRef,
			nil,
			if FFlagLuaAppRespectClipAncestorImpressions then props.respectClipAncestors else nil,
			if FFlagUnifyShortcutBarFixImpressions then signalState else nil
		)
	end

	local props2 = {
		pageContext = props.pageContext,
		parentRef = props.parentRef,
		impressionsTag = props.impressionsTag,
		scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
		sendImpressions = props.sendImpressions,
		dataUpdatedTimestamp = props.dataUpdatedTimestamp,
		viewPortBounds = viewPortBounds,
		viewPortFillBounds = if FFlagLuaAppUseScreenFillBoundsForFrameBoundsImpressions then v else nil,
	}

	if FFlagLuaAppSduiGameDwell then
		props2.visibilityObserver = props.visibilityObserver
	end

	if FFlagOptionalNavigation and navigation == nil then
		props2.pageContext = nil
		return React.createElement(ImpressionsTrackerWithoutNavigation, props2)
	end

	return React.createElement(ImpressionsTracker, props2)
end

return FrameBoundsImpressionsTracker