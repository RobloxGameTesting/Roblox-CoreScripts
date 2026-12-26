local networkRequests = script.networkRequests
local createGetConnectionsByEntityId = require(networkRequests.createGetConnectionsByEntityId)
local types = require(script.types)

local function createRequestThunks(p)
	return {
		GetConnectionsByEntityId = createGetConnectionsByEntityId(p),
	}
end

return {
	config = createRequestThunks,
	Types = types,
	["jest.config"] = script["jest.config"],
}