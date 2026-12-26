local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Loggers = require(parent.Loggers)
local flaggedMutedError = Loggers.flaggedMutedError

local function fn(dict, key, capacity, sortIndex)
	dict[key] = {
		gridApportioningMetadata = {
			{
				sortIndex = sortIndex,
				capacity = capacity,
			},
		},
	}
end

local function fn2(p, capacity, sortIndex)
	for index, value in p.gridApportioningMetadata do
		if value.sortIndex == sortIndex then
			flaggedMutedError("ApportioningSameSortIndex", `Multiple collections at sort index {sortIndex}`)
		elseif sortIndex < value.sortIndex then
			table.insert(p.gridApportioningMetadata, index, {
				sortIndex = sortIndex,
				capacity = capacity,
			})
			return
		end
	end

	table.insert(p.gridApportioningMetadata, {
		sortIndex = sortIndex,
		capacity = capacity,
	})
end

local function addToApportioningData(dict, key, capacity, sortIndex)
	local entry = dict[key]

	if entry then
		fn2(entry, capacity, sortIndex)
	else
		fn(dict, key, capacity, sortIndex)
	end
end

local function populateStartingItemIndices(items)
	for _, item in items do
		local startingItemIndex = 1
		for _, value in item.gridApportioningMetadata do
			value.startingItemIndex = startingItemIndex
			startingItemIndex += value.capacity
		end
	end
end

return {
	addToApportioningData = addToApportioningData,
	populateStartingItemIndices = populateStartingItemIndices,
}