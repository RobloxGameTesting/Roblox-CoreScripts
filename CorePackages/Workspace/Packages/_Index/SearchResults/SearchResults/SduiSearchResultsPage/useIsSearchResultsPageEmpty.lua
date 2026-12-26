local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local useInputData = SduiSharedUtilities.useInputData
local useUiStatus = SduiSharedUtilities.useUiStatus
local UiStatus = SduiSharedUtilities.UiStatus

local function useIsSearchResultsPageEmpty(p: string)
	local uiStatus = useUiStatus(p)
	local inputData = useInputData(p, "search_results_feed")
	local v, v2 = React.useMemo(function(): (boolean, boolean)
		if uiStatus ~= UiStatus.Resolved or typeof(inputData) ~= "table" then
			return false, false
		end

		local entry_order = inputData.entry_order
		local entry_map = inputData.entry_map
		local hasKey = typeof(entry_map) == "table" and next(entry_map) ~= nil

		if entry_order == nil then
			return not hasKey, false
		end

		local hasKey2 = typeof(entry_order) == "table" and next(entry_order) ~= nil

		return not hasKey2 or not hasKey, hasKey2 ~= hasKey
	end, { uiStatus, inputData })

	React.useEffect(function()
		if v2 then
			SduiLogger.reportError(
				SduiErrors.SduiErrorType.InvalidFeedInResponse,
				{
					message = "SDUI search results feed empty with mismatched entry_order/entry_map",
					name = "useIsSearchResultsPageEmpty",
				},
				AppPage.SearchPage
			)
		end
	end, { v2 })

	return v
end

return useIsSearchResultsPageEmpty