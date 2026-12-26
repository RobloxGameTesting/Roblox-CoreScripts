local Home = script:FindFirstAncestor("Home")

local isHomeSortDetailSortIncluded = require(Home.HomeSortDetailPage.isHomeSortDetailSortIncluded)

local function isValidString(value): boolean -- 4 equivalent calls inferred from this helper
	return typeof(value) == "string" and value ~= ""
end

local function buildHomeSortDropDownOptions(p)
	local homeSortDropDownOptions = {}
	if typeof(p) ~= "table" then
		return homeSortDropDownOptions
	end
	local entry_order = p.entry_order
	local entry_map = p.entry_map
	if typeof(entry_order) ~= "table" or typeof(entry_map) ~= "table" then
		return homeSortDropDownOptions
	end

	for storeIndex, entryIdentifier in entry_order do
		local entry = entry_map[entryIdentifier]
		local input_data = if typeof(entry) == "table" then entry.input_data else nil
		local kind = if typeof(input_data) == "table" then input_data.kind else nil
		local value = if typeof(kind) == "table" then kind.value else nil
		local sort_id = if typeof(value) == "table" then value.sort_id else nil
		local title = if typeof(value) == "table" then value.title else nil
		local roblox_component = if typeof(entry) == "table" then entry.roblox_component else nil
		if
			isValidString(entryIdentifier) -- inferred equivalent call
			and isValidString(sort_id) -- inferred equivalent call
			and isValidString(title) -- inferred equivalent call
			and isValidString(roblox_component) -- inferred equivalent call
			and isHomeSortDetailSortIncluded(sort_id, if typeof(kind) == "table" then kind.type else nil)
		then
			table.insert(homeSortDropDownOptions, {
				topicId = tostring(sort_id),
				displayName = title,
				entryIdentifier = entryIdentifier,
				storeIndex = storeIndex,
			})
		end
	end

	return homeSortDropDownOptions
end

return buildHomeSortDropDownOptions