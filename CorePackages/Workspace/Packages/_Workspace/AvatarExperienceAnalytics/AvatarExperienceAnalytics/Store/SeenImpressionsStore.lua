local category = {
	WidgetItems = "WidgetItems",
	UnifiedImpressions = "UnifiedImpressions",
}

local dict = {}

local function getOrCreateCategory(key: string) -- 1 equivalent call inferred from this helper
	if not dict[key] then
		dict[key] = {}
	end
	return dict[key]
end

local function hasSeen(a: string, b: string): boolean
	local entry = dict[a]
	return entry ~= nil and entry[b] == true
end

local function markSeen(p: string, key: string)
	getOrCreateCategory(p)[key] = true -- inferred equivalent call
end

local function clearCategory(key: string)
	dict[key] = nil
end

local function clear()
	table.clear(dict)
end

return {
	Category = category,
	hasSeen = hasSeen,
	markSeen = markSeen,
	clearCategory = clearCategory,
	clear = clear,
}