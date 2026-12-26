local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local fetchHomePage = require(Home.fetchHomePage)
local GetSiteMessageStore = require(parent.SiteMessageStore).GetSiteMessageStore

local function refreshHomePage(requestIntent: string?, contextualFeatures, flag: boolean?)
	if flag ~= false then
		GetSiteMessageStore(false).refreshSiteAlertInfo()
	end

	local loadTimer = SduiSharedUtilities.SduiLoadTimer.createLoadTimer(AppPage.Home)
	loadTimer.start("refresh")
	local homePage = fetchHomePage(loadTimer, {
		forceRefresh = true,
		requestIntent = requestIntent,
		contextualFeatures = contextualFeatures,
	})
	if not homePage then
		return nil
	end
	return homePage:finally(function()
		loadTimer.logRefreshComplete()
	end)
end

return refreshHomePage