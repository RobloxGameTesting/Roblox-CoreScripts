local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)

local function convertApiMomentComments(data)
	if type(data) ~= "table" then
		return nil
	end

	if
		type(data.creatorEnabled) ~= "boolean"
		or type(data.viewerCanRead) ~= "boolean"
		or type(data.viewerCanWrite) ~= "boolean"
	then
		return nil
	end

	return {
		count = if type(data.count) == "number" then data.count else nil,
		countIsCapped = if type(data.countIsCapped) == "boolean" then data.countIsCapped else nil,
		creatorEnabled = data.creatorEnabled,
		viewerCanRead = data.viewerCanRead,
		viewerCanWrite = data.viewerCanWrite,
	}
end

return convertApiMomentComments