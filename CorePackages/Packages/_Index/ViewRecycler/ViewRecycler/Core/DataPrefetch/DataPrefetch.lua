local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local Types = require(ViewRecycler.Core.Types)

local edge = table.freeze({
	Start = "start",
	End = "end",
})

local DataPrefetch = { Edge = edge }

function DataPrefetch.resolve(options)
	local startItems = if options == nil then 0 else options.startItems or 0
	local endItems = if options == nil then 0 else options.endItems or 0
	assert(startItems >= 0 and startItems % 1 == 0, "DataPrefetch: startItems must be a non-negative integer")
	assert(endItems >= 0 and endItems % 1 == 0, "DataPrefetch: endItems must be a non-negative integer")
	return {
		startItems = startItems,
		endItems = endItems,
	}
end

return table.freeze(DataPrefetch)