local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local RobloxAppEnums = require(parent.RobloxAppEnums)
local SearchTypes = RobloxAppEnums.SearchTypes

local DiscoveryUtils = require(parent.DiscoveryUtils)
local isSearchTypeInOmniSearch = DiscoveryUtils.isSearchTypeInOmniSearch

local SduiCoreSystem = require(parent.SduiCoreSystem)

local function resolveSearchQuery(p)
	local actionParams = if p then p.actionParams else nil
	if actionParams == nil then
		return nil
	end

	local searchQuery = actionParams.searchQuery
	if typeof(searchQuery) ~= "string" or searchQuery == "" then
		return nil
	end

	return searchQuery
end

local function resolveSearchType(p)
	local actionParams = if p then p.actionParams else nil
	local searchType = if actionParams then actionParams.searchType else nil
	if searchType == nil or searchType == "" then
		return SearchTypes.TopResults
	end

	if typeof(searchType) ~= "string" or SearchTypes[searchType] == nil then
		return nil
	end

	if not isSearchTypeInOmniSearch(searchType) then
		return nil
	end

	return searchType
end

local function resolveIsAutocompleteSuggestion(p): boolean
	local actionParams = if p then p.actionParams else nil
	local isAutocompleteSuggestion = if actionParams then actionParams.isAutocompleteSuggestion else nil
	return isAutocompleteSuggestion == true
end

return {
	resolveSearchQuery = resolveSearchQuery,
	resolveSearchType = resolveSearchType,
	resolveIsAutocompleteSuggestion = resolveIsAutocompleteSuggestion,
}