local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local function toLegacyAutocompleteSuggestion(data)
	if data == nil then
		return nil
	end
	if typeof(data.prefix) ~= "string" or data.suggestions == nil then
		DiscoveryEventErrorLogger.reportError(
			"SearchAutocomplete",
			"toLegacyAutocompleteSuggestion: ranked data has no prefix or suggestions"
		)
		return nil
	end
	local entries = {}
	for _, suggestion in data.suggestions do
		local search_query = suggestion.search_query
		if typeof(search_query) ~= "string" or search_query == "" then
			DiscoveryEventErrorLogger.reportError(
				"SearchAutocomplete",
				"toLegacyAutocompleteSuggestion: row has no search_query"
			)
			return nil
		end
		local suggestion_type = suggestion.suggestion_type
		if suggestion_type == "SUGGESTION_TYPE_RICH" then
			table.insert(entries, {
				type = 0,
				searchQuery = search_query,
				canonicalTitle = if suggestion.canonical_title and suggestion.canonical_title ~= ""
					then suggestion.canonical_title
					else search_query,

				universeId = suggestion.universe_id,
				position = suggestion.position,
			})
		elseif suggestion_type == "SUGGESTION_TYPE_QUERY" or suggestion_type == "SUGGESTION_TYPE_TRENDING_QUERY" then
			table.insert(entries, {
				type = 1,
				searchQuery = search_query,
				position = suggestion.position,
			})
		else
			DiscoveryEventErrorLogger.reportError(
				"SearchAutocomplete",
				"toLegacyAutocompleteSuggestion: unsupported suggestion_type",
				{ suggestionType = tostring(suggestion_type) }
			)
			return nil
		end
	end
	return {
		prefix = data.prefix,
		algorithmName = data.algorithm_name or "",
		entries = entries,
	}
end

return toLegacyAutocompleteSuggestion