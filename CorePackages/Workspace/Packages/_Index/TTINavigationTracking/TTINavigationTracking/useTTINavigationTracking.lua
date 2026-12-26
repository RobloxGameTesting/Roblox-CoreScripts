local TTINavigationTracking = script:FindFirstAncestor("TTINavigationTracking")
local parent = TTINavigationTracking.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local RobloxAppNavigation = require(parent.RobloxAppNavigation)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableOnScreenAPIIntegration = SharedFlags.FFlagEnableOnScreenAPIIntegration
local FFlagLuaAppNavTTIMeasurementV2 = SharedFlags.FFlagLuaAppNavTTIMeasurementV2

local useOnScreenNavigationListener =
	if FFlagEnableOnScreenAPIIntegration then RobloxAppNavigation.useOnScreenNavigationListener else nil

local TimeToInteractiveTracker = require(parent.TimeToInteractiveTracker).TimeToInteractiveTracker
local Milestone = TimeToInteractiveTracker.Milestone
local hooks = TimeToInteractiveTracker.Hooks or nil
local trackMilestone = TimeToInteractiveTracker.trackMilestone or nil

local function useTTINavigationTracking(key: string)
	hooks.useTTIRenderAndMountedTracking(key)

	local navigation = useNavigation()

	local function endNavigation() -- 2 equivalent calls inferred from this helper
		if FFlagLuaAppNavTTIMeasurementV2 then
			TimeToInteractiveTracker.discardOlderNavigationStarts(key)
			TimeToInteractiveTracker.trackEndAtNextFrame(key)
		else
			TimeToInteractiveTracker.trackEnd(key)
		end
	end

	local function onWillFocus() -- 1 equivalent call inferred from this helper
		local event = TimeToInteractiveTracker.getEvents(false)[key]
		if event and event.startTime then
			trackMilestone(key, Milestone.RenderStarted)
		end
	end
	local function onDidFocus() -- 1 equivalent call inferred from this helper
		local event = TimeToInteractiveTracker.getEvents(false)[key]
		if not event or not event.startTime then
			return
		end
		trackMilestone(key, Milestone.SurfaceMounted)
		endNavigation() -- inferred equivalent call
	end

	if FFlagEnableOnScreenAPIIntegration then
		useOnScreenNavigationListener(function()
			if navigation.isFocused() then
				return
			end
			onWillFocus() -- inferred equivalent call
			onDidFocus() -- inferred equivalent call
		end, nil)
	end

	React.useEffect(function()
		endNavigation() -- inferred equivalent call

		local listener = navigation.addListener(RoactNavigation.Events.WillFocus, onWillFocus)
		local listener2 = navigation.addListener(RoactNavigation.Events.DidFocus, onDidFocus)
		return function()
			listener.remove()
			listener2.remove()
		end
	end, {})
end

return useTTINavigationTracking