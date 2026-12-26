local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local getSduiClientPageScope = require(parent.SduiCoreSystem).getSduiClientPageScope

local fields = {
	SelectedPill = "selectedPill",
	Suggestions = "suggestions",
}

local function isOptionId(value): boolean -- 1 equivalent call inferred from this helper
	return typeof(value) == "string" and value ~= ""
end

local function getSelectedOptionForRequest(p: string)
	local value = getSduiClientPageScope(p).get(fields.SelectedPill)
	if isOptionId(value) then -- inferred equivalent call
		return value
	end
	return nil
end

local function freezeSuggestions(p: string, list)
	local sduiClientPageScope = getSduiClientPageScope(p)
	if #list == 0 or sduiClientPageScope.get(fields.Suggestions) ~= nil then
		return
	end
	sduiClientPageScope.set(fields.Suggestions, list)
end

local function getSuggestionsForRequest(p: string)
	return getSduiClientPageScope(p).get(fields.Suggestions)
end

local function clear(p: string)
	local sduiClientPageScope = getSduiClientPageScope(p)
	sduiClientPageScope.set(fields.SelectedPill, nil)
	sduiClientPageScope.set(fields.Suggestions, nil)
end

return {
	Fields = fields,
	clear = clear,
	getSelectedOptionForRequest = getSelectedOptionForRequest,
	freezeSuggestions = freezeSuggestions,
	getSuggestionsForRequest = getSuggestionsForRequest,
}