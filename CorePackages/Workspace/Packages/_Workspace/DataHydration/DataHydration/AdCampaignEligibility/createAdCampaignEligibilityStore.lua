local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Players = game:GetService("Players")

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local Signals = require(parent.Signals)

local FFlagBuildAgentAdCampaignRefreshEligibility = require(parent.SharedFlags).FFlagBuildAgentAdCampaignRefreshEligibility

local fetchAdCampaignEligibility = require(script.Parent.fetchAdCampaignEligibility)
local AdCampaignEligibilityStoreTypes = require(script.Parent.AdCampaignEligibilityStoreTypes)

local function createAdCampaignEligibilityStore(p)
	local currentFetchAdCampaignEligibility = fetchAdCampaignEligibility
	if p and p.fetchEligibility then
		currentFetchAdCampaignEligibility = p.fetchEligibility
	end
	local fn
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		ignoreResponsesAfterTimeout = FFlagBuildAgentAdCampaignRefreshEligibility,
		onClear = if FFlagBuildAgentAdCampaignRefreshEligibility
			then function()
				fn()
			end
			else nil,

		fetchFn = function(p: string, _)
			return currentFetchAdCampaignEligibility(tonumber(p))
		end,
	})
	local effects = {}
	local v = if FFlagBuildAgentAdCampaignRefreshEligibility then {} else nil

	local function fetchEligibility(p: number, callback)
		if FFlagBuildAgentAdCampaignRefreshEligibility then
			local text = tostring(p)
			local requestInQueueOrInFlight = dataResolver.isRequestInQueueOrInFlight(text)
			if not requestInQueueOrInFlight and callback == nil then
				return dataResolver.fetchItem(text)
			end

			local cachedItem = dataResolver.getCachedItem(text)
			local entry = v[text]
			if entry ~= nil then
				entry.pending = true
				if callback ~= nil then
					table.insert(entry.nextCallbacks, callback)
				end
				return cachedItem
			end

			local state = { pending = requestInQueueOrInFlight, callbacks = {}, nextCallbacks = {} }
			if callback ~= nil then
				table.insert(if requestInQueueOrInFlight then state.nextCallbacks else state.callbacks, callback)
			end
			v[text] = state
			if not requestInQueueOrInFlight then
				dataResolver.fetchItem(text)
			end
			state.dispose = Signals.createEffect(function(p)
				local data = cachedItem.data(p)
				local status = cachedItem.status(p)
				if status == "NotReady" or dataResolver.isRequestInQueueOrInFlight(text) then
					return
				end

				local callbacks = state.callbacks
				state.callbacks = state.nextCallbacks
				state.nextCallbacks = {}
				if state.pending then
					state.pending = false
					dataResolver.fetchItem(text)
				else
					v[text] = nil
					if state.dispose ~= nil then
						state.dispose()
					end
				end
				for _, callback in callbacks do
					callback(if status == "Ready" then data else nil)
				end
			end)
			return cachedItem
		end

		local text = tostring(p)
		if not dataResolver.isRequestInQueueOrInFlight(text) then
			return dataResolver.fetchItem(text)
		end

		local cachedItem = dataResolver.getCachedItem(text)
		if effects[text] == nil then
			local effect = Signals.createEffect(function(p)
				cachedItem.data(p)
				cachedItem.status(p)
				if dataResolver.isRequestInQueueOrInFlight(text) then
					return
				end

				local effect = effects[text]
				effects[text] = nil
				if effect ~= nil then
					effect()
				end
				dataResolver.fetchItem(text)
			end)
			effects[text] = effect
		end
		return cachedItem
	end

	fn = function()
		if FFlagBuildAgentAdCampaignRefreshEligibility then
			for k, v2 in v do
				v[k] = nil
				if v2.dispose ~= nil then
					v2.dispose()
				end
			end
			return
		end
		for k, effect in effects do
			effects[k] = nil
			effect()
		end
	end
	local localPlayer = Players.LocalPlayer
	local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
		if Players.LocalPlayer ~= localPlayer then
			localPlayer = Players.LocalPlayer
			fn()
		end
	end)

	return {
		getEligibility = function(p)
			return dataResolver.getCachedItem(tostring(p))
		end,
		fetchEligibility = fetchEligibility,
		getAndFetchEligibility = function(p)
			return dataResolver.getAndFetchItem(tostring(p))
		end,
		clear = function()
			fn()
			dataResolver.clear()
		end,
		dispose = function()
			fn()
			if localPlayerChangedConnection ~= nil then
				localPlayerChangedConnection:Disconnect()
				localPlayerChangedConnection = nil
			end
			dataResolver.dispose()
		end,
	}
end

return createAdCampaignEligibilityStore