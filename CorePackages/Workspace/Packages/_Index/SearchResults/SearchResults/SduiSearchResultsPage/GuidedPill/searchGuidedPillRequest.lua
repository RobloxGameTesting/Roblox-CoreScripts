local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local Promise = require(parent.Promise)
local getSduiClientPageScope = require(parent.SduiCoreSystem).getSduiClientPageScope
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local SduiSearchGuidedPillScope = require(script.Parent.SduiSearchGuidedPillScope)

local Fields = SduiSearchGuidedPillScope.Fields

local function isBusy(configKey: string) -- 2 equivalent calls inferred from this helper
	return getSduiApiStore().isInFlight(configKey)
end

local function nonEmptyString(kind: string?): string? -- 2 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then kind else nil
end

local function readBoundSuggestions(suggestions)
	local boundSuggestions = {}
	if suggestions == nil then
		return boundSuggestions
	end
	for _, suggestion in suggestions do
		local id = nonEmptyString(suggestion.id) -- inferred equivalent call
		local query = nonEmptyString(suggestion.displayName) -- inferred equivalent call
		if id ~= nil and string.match(id, "^sug_%d+$") and query ~= nil then
			table.insert(boundSuggestions, { id = id, query = query })
		end
	end
	return boundSuggestions
end

local function isKnownOption(configKey: string, selectedOption: string, boundSuggestions): boolean -- 1 equivalent call inferred from this helper
	if selectedOption == "orig" then
		return true
	end
	local suggestions = SduiSearchGuidedPillScope.getSuggestionsForRequest(configKey)
	local suggestions2 = if suggestions ~= nil then suggestions else boundSuggestions
	for _, suggestion in suggestions2 do
		if suggestion.id == selectedOption then
			return true
		end
	end
	return false
end

local function rollBack(configKey: string, selectedOption: string, value) -- 1 equivalent call inferred from this helper
	local sduiClientPageScope = getSduiClientPageScope(configKey)
	if sduiClientPageScope.get(Fields.SelectedPill) ~= selectedOption then
		return
	end
	sduiClientPageScope.set(Fields.SelectedPill, value)
	if value == nil then
		sduiClientPageScope.set(Fields.Suggestions, nil)
	end
end

local function tapPill(data)
	local configKey = data.configKey
	local selectedOption = data.selectedOption
	if isBusy(configKey) then -- inferred equivalent call
		return nil
	end

	local boundSuggestions = readBoundSuggestions(data.suggestions)
	local sduiClientPageScope = getSduiClientPageScope(configKey)
	if not isKnownOption(configKey, selectedOption, boundSuggestions) then -- inferred equivalent call
		if data.onUnknownOption then
			data.onUnknownOption()
		end
		return nil
	end
	local result = sduiClientPageScope.get(Fields.SelectedPill)
	if typeof(result) == "string" and result == selectedOption then
		return nil
	end

	SduiSearchGuidedPillScope.freezeSuggestions(configKey, boundSuggestions)
	sduiClientPageScope.set(Fields.SelectedPill, selectedOption)
	return getSduiApiStore().refreshFromApi({ configKey = configKey, loadTimer = data.loadTimer }):andThen(function(p)
		if p == nil then
			SduiSearchGuidedPillScope.clear(configKey)
			return Promise.reject("Guided pill refresh released")
		end
		return p
	end)
		:catch(function(err)
			rollBack(configKey, selectedOption, result) -- inferred equivalent call
			return Promise.reject(err)
		end)
end

local function refreshFeed(p)
	if isBusy(p.configKey) then -- inferred equivalent call
		return nil
	end
	return getSduiApiStore().refreshFromApi({ configKey = p.configKey, loadTimer = p.loadTimer }):andThen(function(p2)
		if p2 == nil then
			SduiSearchGuidedPillScope.clear(p.configKey)
		end
		return p2
	end)
		:catch(function() end)
end

return {
	tapPill = tapPill,
	refreshFeed = refreshFeed,
}