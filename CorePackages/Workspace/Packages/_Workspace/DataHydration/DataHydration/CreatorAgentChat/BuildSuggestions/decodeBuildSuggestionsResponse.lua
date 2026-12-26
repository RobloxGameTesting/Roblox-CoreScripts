local parent = script:FindFirstAncestor("DataHydration").Parent

local FFlagBuildFTUXChipInfiniteScroll = require(parent.SharedFlags).FFlagBuildFTUXChipInfiniteScroll

local function decodeBuildSuggestionsResponse(data)
	local chips = if typeof(data) == "table" then data.chips else nil
	local options = if typeof(chips) == "table" then chips.options else nil
	if typeof(options) ~= "table" then
		error("build suggestions response is missing chips.options")
	end

	local chips2 = {}
	for _, option in options do
		if typeof(option) == "table" and typeof(option.value) == "string" and option.value ~= "" then
			table.insert(chips2, {
				value = option.value,
				id = if typeof(option.id) == "string" and option.id ~= "" then option.id else nil,
			})
		end
	end

	local prompt = if typeof(data.prompt) == "string" then data.prompt else nil
	local seed = if FFlagBuildFTUXChipInfiniteScroll and typeof(data.seed) == "string" then data.seed else nil
	local cursor = if FFlagBuildFTUXChipInfiniteScroll and typeof(data.cursor) == "string" then data.cursor else nil
	return { prompt = prompt, seed = seed, cursor = cursor, chips = chips2 }
end

return decodeBuildSuggestionsResponse