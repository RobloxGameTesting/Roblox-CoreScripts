local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataStatus = DataHydrationTypes.DataStatus

local fetchAvatarBackground = require(script.Parent.fetchAvatarBackground)
local getAvatarBackgroundImageUrl = require(script.Parent.getAvatarBackgroundImageUrl)
local AvatarBackgroundStoreTypes = require(script.Parent.AvatarBackgroundStoreTypes)

local function createAvatarBackgroundStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }
	local dict = {}

	local function rejectPending() -- 1 equivalent call inferred from this helper
		local v = dict
		dict = {}
		for _, fn in v do
			fn("avatar background store was cleared")
		end
	end

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchAvatarBackground(p, v)
	end, {
		cache = { ttlSeconds = options2.ttlSeconds },
		resolver = { replaceItems = true, onClear = rejectPending },
	})

	local function getAndFetchAvatarBackground(p) -- 2 equivalent calls inferred from this helper
		return (singleEntityResolver.getAndFetch(tonumber(p)))
	end

	local function getAndFetchAvatarBackgroundImageUrl(p, p2)
		local data = getAndFetchAvatarBackground(p).data(p2) -- inferred equivalent call
		local assetId = data and data.assetId
		return if assetId then getAvatarBackgroundImageUrl(assetId) else nil
	end

	local function awaitAvatarBackground(p)
		local fetchAvatarBackground = getAndFetchAvatarBackground(p) -- inferred equivalent call
		return Promise.new(function(resolve, reject, onCancel)
			local done = false
			local effect
			local key = {}
			local function settle() -- 2 equivalent calls inferred from this helper
				done = true
				dict[key] = nil
				if effect then
					effect()
				end
			end
			dict[key] = function(err)
				if done then
					return
				end
				done = true
				reject(err)
				task.defer(settle)
			end
			effect = Signals.createEffect(function(p)
				local status = fetchAvatarBackground.status(p)
				if done or status == DataStatus.NotReady then
					return
				end
				if status == DataStatus.Ready then
					resolve(fetchAvatarBackground.data(false) or {})
				else
					reject("Avatar background lookup failed")
				end
				settle() -- inferred equivalent call
			end)
			if done then
				settle() -- inferred equivalent call
			end
			onCancel(settle)
		end)
	end

	return {
		getAndFetchAvatarBackground = getAndFetchAvatarBackground,
		getAndFetchAvatarBackgroundImageUrl = getAndFetchAvatarBackgroundImageUrl,
		awaitAvatarBackground = awaitAvatarBackground,
		clear = singleEntityResolver.clear,
		dispose = function()
			rejectPending() -- inferred equivalent call
			singleEntityResolver.dispose()
		end,
	}
end

return createAvatarBackgroundStore