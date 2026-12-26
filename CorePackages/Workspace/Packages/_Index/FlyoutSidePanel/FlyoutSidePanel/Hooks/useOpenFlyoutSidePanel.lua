local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)

local useSetDrawerVisible = require(parent.Drawer).Hooks.useSetDrawerVisible
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local FlyoutAnalytics = require(script.Parent.Parent.Analytics.FlyoutAnalytics)
local FlyoutTooltipManager = require(script.Parent.Parent.FlyoutTooltipManager)

local function useOpenFlyoutSidePanel(p: string?)
	local setDrawerVisible = useSetDrawerVisible()
	local roactService = useRoactService(AppEventIngestService)

	return React.useCallback(function()
		FlyoutAnalytics.sendPageLoadEvent(roactService, p)
		setDrawerVisible(true)
		FlyoutTooltipManager:flyoutSidePanelOpened()
	end, { setDrawerVisible, roactService, p })
end

return useOpenFlyoutSidePanel