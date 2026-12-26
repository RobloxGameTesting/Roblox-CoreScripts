local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Signals = require(parent.Signals)
local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset
local experimentOverride = require(script.Parent.Parent.experimentOverride)
local enabled = FFlagDataHydrationAccountReset and experimentOverride.isEnabled()

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local fetchPreviewSpecs = require(script.Parent.fetchPreviewSpecs)
local PreviewSpecsTypes = require(script.Parent.PreviewSpecsTypes)

local function createPreviewSpecsStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(_: string, _)
			return fetchPreviewSpecs(v)
		end,
	})
	local function fn(_): string
		return "preview-specs"
	end
	if enabled then
		local count = 0
		fn = require(parent.SignalsUtils).createSessionScopedSignal(function(): string
			count += 1
			return `preview-specs:{count}`
		end)
	end

	return {
		getCachedPreviewSpecs = function(p)
			return (dataResolver.getCachedItem(fn(p)))
		end,
		getAndFetchPreviewSpecs = function(p)
			return (dataResolver.getAndFetchItem(fn(p)))
		end,
		refreshPreviewSpecs = function()
			if not enabled then
				dataResolver.clear()
			end
			return (dataResolver.fetchItem(fn(false)))
		end,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createPreviewSpecsStore