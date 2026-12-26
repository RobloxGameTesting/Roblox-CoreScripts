local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local function isAutocompleteSelectionFresh(p: string?, prefix: string, key: number, search_query: string): boolean
	local inputData = if p then SduiSharedUtilities.getSduiApiStore().getInputData(p, "suggestions") else nil

	local suggestion = if inputData and inputData.suggestions then inputData.suggestions[key] else nil
	return inputData ~= nil
		and inputData.prefix == prefix
		and suggestion ~= nil
		and suggestion.search_query == search_query
end

return isAutocompleteSelectionFresh