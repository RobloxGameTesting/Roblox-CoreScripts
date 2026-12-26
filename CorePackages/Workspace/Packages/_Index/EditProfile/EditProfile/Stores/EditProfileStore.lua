local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local Signals = require(parent.Signals)

local DataHydration = require(parent.DataHydration)
local createDataCache = DataHydration.createDataCache
local createDataResolver = DataHydration.createDataResolver
local fetchUserDescription = require(script.Parent.Requests.fetchUserDescription)
local fetchUsernameChangePrice = require(script.Parent.Requests.fetchUsernameChangePrice)
local updateUserDescription = require(script.Parent.Requests.updateUserDescription)

local dataCache = createDataCache()
local dataResolver = createDataResolver({
	cache = dataCache,
	supportsMultiGet = false,
	fetchFn = fetchUserDescription,
	queueProcessDelaySec = 0,
})

local function getDescription(p: string)
	local fetchItem = dataResolver.getAndFetchItem(p)
	return fetchItem
end

local dataCache2 = createDataCache()
local dataResolver2 = createDataResolver({
	cache = dataCache2,
	supportsMultiGet = false,
	fetchFn = fetchUsernameChangePrice,
	queueProcessDelaySec = 0,
})

local function getUsernameChangePrice(p: string)
	return dataResolver2.getAndFetchItem(p)
end

local function updateDescription(p: string, p2: string)
	return updateUserDescription(p2):andThen(function(p3)
		dataCache.replaceItem(p, p3)
		return p3
	end)
end

return {
	getDescription = getDescription,
	getUsernameChangePrice = getUsernameChangePrice,
	updateDescription = updateDescription,
}