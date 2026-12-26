local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer

local fetchSearchResultsPageIfNeeded = require(script.Parent.fetchSearchResultsPageIfNeeded)

local function navigateToSearchResults(kind: string, p: string, p2: string, callback)
	if kind ~= nil and kind ~= "" then
		local loadTimer = SduiLoadTimer.createLoadTimer(AppPage.SearchPage)
		loadTimer.start("navigate")
		fetchSearchResultsPageIfNeeded(kind, p, p2, loadTimer)
	end

	callback()
end

return navigateToSearchResults