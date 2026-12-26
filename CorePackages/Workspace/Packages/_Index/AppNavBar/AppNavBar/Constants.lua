local parent = script.Parent
local parent2 = parent.Parent

local AppPage = require(parent2.RobloxAppEnums).AppPage

local SharedFlags = require(parent2.SharedFlags)
local FFlagAppIaHomeSubTab = SharedFlags.FFlagAppIaHomeSubTab
local FFlagAppIaHomeCampaignSubTab = SharedFlags.FFlagAppIaHomeCampaignSubTab
local FFlagEnableIsChartsInSubTab = SharedFlags.FFlagEnableIsChartsInSubTab
local FlyoutSidePanelIXP = require(parent2.SharedExperimentDefinition).FlyoutSidePanelIXP

local Constants = {
	STUDIO_CTA_EVENT_CONTEXT = "StudioCTA",
	STUDIO_CTA_EVENT_NAME_OPEN = "OpenStudioCreatePage",
	STUDIO_CTA_EVENT_NAME_MOUNT = "MountStudioButton",
	HOME_CONTAINER_SUB_TAB_PAGES = if FFlagAppIaHomeSubTab then { AppPage.Home, AppPage.Games } else nil,
}
if FFlagEnableIsChartsInSubTab and FFlagAppIaHomeSubTab and not FlyoutSidePanelIXP.isChartsInSubTab() then
	table.remove(Constants.HOME_CONTAINER_SUB_TAB_PAGES, 2)
end
if FFlagAppIaHomeCampaignSubTab and FFlagAppIaHomeSubTab then
	table.insert(Constants.HOME_CONTAINER_SUB_TAB_PAGES, AppPage.Campaign)
end

return Constants