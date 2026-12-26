local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local Promise = require(parent.Promise)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiLoadTimer = require(parent.SduiSharedUtilities).SduiLoadTimer

local fetchHomePage = require(Home.fetchHomePage)

local FFlagSduiRefreshFeedItemIsOmissionExpected = require(parent.SharedFlags).FFlagSduiRefreshFeedItemIsOmissionExpected

local function refreshHomePageFeedItem(topicId: string, feedItemKey: string, requestIntent: string, reportError, p)
	local loadTimer = SduiLoadTimer.createLoadTimer(AppPage.Home)
	loadTimer.start("feed-item-refresh")

	local homePage = fetchHomePage(loadTimer, {
		requestIntent = requestIntent,
		contextualFeatures = p.contextFeatures,
		focusedRefresh = {
			topicId = topicId,
			feedItemKey = feedItemKey,
			reportError = reportError,
			isOmissionExpected = if FFlagSduiRefreshFeedItemIsOmissionExpected then p.isOmissionExpected else nil,
		},
	})
	return homePage:andThen(function(p)
		loadTimer.logRefreshComplete()
		return p
	end, function(err)
		loadTimer.logRefreshComplete()
		return Promise.reject(err)
	end)
end

return refreshHomePageFeedItem