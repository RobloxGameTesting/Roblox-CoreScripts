local UiShellEvents = script:FindFirstAncestor("UiShellEvents")
local parent = UiShellEvents.Parent
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local getCurrentRouteState = require(parent.Navigation).getCurrentRouteState
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local AppUserInputService = require(parent.RoactServiceTags).AppUserInputService
local uiStatusBarTappedEvent = require(UiShellEvents.Analytics.uiStatusBarTappedEvent)

local function useLogStatusBarTapped(p: string?)
	local roactService = useRoactService(AppEventIngestService)
	local roactService2 = useRoactService(AppUserInputService)
	local navigation = useNavigation()

	local currentRouteState = getCurrentRouteState(navigation) or {}
	local page = p or currentRouteState.name or "Unknown"

	React.useEffect(function()
		local statusBarTappedConnection = roactService2.StatusBarTapped:Connect(function()
			uiStatusBarTappedEvent(roactService, "StatusBar", { page = page })
		end)

		return function()
			statusBarTappedConnection:Disconnect()
		end
	end, { roactService, roactService2, page })
end

return useLogStatusBarTapped