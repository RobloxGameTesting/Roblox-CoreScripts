local DiscoveryUtils = script:FindFirstAncestor("DiscoveryUtils")
local parent = DiscoveryUtils.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)
local DiscoveryClientAppStorage = require(DiscoveryUtils.DiscoveryClientAppStorage)

local function makeDiscoveryNetworkCallWithCacheFallback(object, p, p2: number)
	return object:andThen(function(p)
		return p
	end)
		:catch(function(err)
			local success, result = pcall(function()
				return DiscoveryClientAppStorage.getJsonStorageData(p, p2)
			end)

			if not success then
				return Promise.reject(result)
			end

			if result then
				return Promise.resolve({
					responseBody = result,
					isFromCache = true,
				})
			end

			return Promise.reject(err)
		end)
end

return makeDiscoveryNetworkCallWithCacheFallback