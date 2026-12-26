local NextDataExpirationTimeRodux = script:FindFirstAncestor("NextDataExpirationTimeRodux")
local SetNextDataExpirationTime = require(NextDataExpirationTimeRodux.SetNextDataExpirationTime)
local ExpirationTimeNamespace = require(NextDataExpirationTimeRodux.ExpirationTimeNamespace)

local parent = NextDataExpirationTimeRodux.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)

local function initializeExpirationTimes()
	local result = {}
	for _, key in ExpirationTimeNamespace do
		result[key] = {}
	end

	return result
end

local function reducer(byNamespace, data)
	byNamespace = byNamespace or initializeExpirationTimes()

	if data.type == SetNextDataExpirationTime.name then
		assert(byNamespace, "state should always exist, assert for linter")
		local namespace = data.namespace
		local key = data.key
		assert(namespace, "SetNextDataExpirationTime does not have a valid namespace")
		assert(key, `SetNextDataExpirationTime does not have a valid key for namespace {namespace}`)

		local entry = byNamespace[namespace]
		if not entry then
			warn(`No namespace {namespace} defined in NextDataExpirationTimeReducer for action`)
			return byNamespace
		end
		assert(entry, "namespaceState should always exist, assert for linter")

		local clone = table.clone(entry)
		clone[key] = data.nextDataExpirationTime

		local clone2 = table.clone(byNamespace)
		clone2[namespace] = clone
		return clone2
	end

	return byNamespace
end

return {
	key = "NextDataExpirationTimeKey",
	reducer = reducer,
}