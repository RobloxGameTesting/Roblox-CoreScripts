local DiscoveryAvailability = script:FindFirstAncestor("DiscoveryAvailability")
local parent = DiscoveryAvailability.Parent

local Signals = require(parent.Signals)

local CacheStoreTypes = require(script.Parent.CacheStoreTypes)

local function createCacheStore()
	local signal, setHomePageDataSource = Signals.createSignal(nil)

	return {
		getHomePageDataSource = signal,
		setHomePageDataSource = setHomePageDataSource,
	}
end

return Signals.createComputed(createCacheStore)