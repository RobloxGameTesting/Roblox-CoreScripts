local getInventorySearchKey = require(script.Parent.getInventorySearchKey)

local function getInventorySearchFetchKey(p: string, p2: string): string
	return `{getInventorySearchKey(p)}-{p2}`
end

return getInventorySearchFetchKey