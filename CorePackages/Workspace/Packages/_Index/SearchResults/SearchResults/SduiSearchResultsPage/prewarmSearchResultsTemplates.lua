local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer

local function prewarmSearchResultsTemplates()
	local loadTimer = SduiLoadTimer.createLoadTimer(`{AppPage.SearchPage}Prewarm`)
	loadTimer.start("preload")

	local sduiTemplates = SduiSharedUtilities.fetchSduiTemplates({
		surfaceKeys = { AppPage.SearchPage },
		loadTimer = loadTimer,
	})

	sduiTemplates:catch(function(err)
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToPrewarmTemplates, {
			message = SduiParseHelpers.stringifyValue(err),
			name = AppPage.SearchPage,
		}, AppPage.SearchPage)
	end)

	return sduiTemplates
end

return prewarmSearchResultsTemplates