local sortLoadSources = {}

local function setSortLoadSource(key: string, sortLoadSource: string?)
	if sortLoadSource then
		sortLoadSources[key] = sortLoadSource
	else
		sortLoadSources[key] = nil
	end
end

local function getSortLoadSource(key: string)
	return sortLoadSources[key]
end

return {
	GameSortLoadSourceType = {
		API = "API",
		ClientFallbackCache = "ClientFallbackCache",
	},

	setSortLoadSource = setSortLoadSource,
	getSortLoadSource = getSortLoadSource,
}