local Home = script:FindFirstAncestor("Home")

local HomeSortDetailConstants = require(Home.HomeSortDetailPage.HomeSortDetailConstants)

local function getHomeSortDetailPageKey(kind: string?, p: number?): string
	local v = (kind == nil or kind == "") and "Unknown" or kind
	if p ~= nil then
		return `{HomeSortDetailConstants.ConfigKeyPrefix}-{v}-{p}`
	end
	return `{HomeSortDetailConstants.ConfigKeyPrefix}-{v}`
end

return getHomeSortDetailPageKey