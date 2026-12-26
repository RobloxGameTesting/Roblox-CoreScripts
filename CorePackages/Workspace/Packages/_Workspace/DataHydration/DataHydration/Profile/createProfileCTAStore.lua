local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)
local result = require(parent.Loggers).Logger:new(script.Name)

local Requests = require(DataHydration.Profile.Requests)
local ProfileCTAEnums = require(DataHydration.Profile.Enums.ProfileCTAEnums)
local hydratePresenceFromProfileMetadata = require(DataHydration.Profile.hydratePresenceFromProfileMetadata)

local FFlagProfileCTAHydratePresenceFromMetadata = require(DataHydration.Flags.FFlagProfileCTAHydratePresenceFromMetadata)

local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor
local FFlagGameJoinCardSupportedActions = require(parent.SharedFlags).FFlagGameJoinCardSupportedActions
local FFlagUserListActionsV2 = require(parent.SharedFlags).FFlagUserListActionsV2

game:DefineFastInt("ProfileCTAStoreProcessDelaySec", 1)
local function fn() -- 1 equivalent call inferred from this helper
	return game:GetFastInt("ProfileCTAStoreProcessDelaySec")
end

local queueProcessDelaySec = game:DefineFastInt("ProfileJoinUserActionsProcessDelaySec", 0)

local list = {
	{
		component = "Actions",
		excludeContextualActions = true,
	},
}

local list2 = {
	{
		component = "Actions",
		excludeContextualActions = true,
		isActionsV2Supported = true,
		supportedActions = require(DataHydration.Profile.UserListSupportedActions),
	},
}

local list3 = {
	{
		component = "JoinUserActions",
		supportedActions = if FFlagGameJoinCardSupportedActions
			then require(DataHydration.Profile.JoinUserActionsSupportedActions)
			else nil,
	},
}

local function createProfileCTAStore(p)
	local dataCache = createDataCache()

	local dataCache2 = if FFlagJoinabilityCTARefactor then createDataCache() else nil

	local v = if FFlagJoinabilityCTARefactor and p and p.components
		then p.components
		elseif FFlagUserListActionsV2 then list2
		else list

	local component = if FFlagJoinabilityCTARefactor and v[1] then v[1].component else "Actions"

	local function fetchComponent(p, p2, component: string, flag: boolean?) -- 1 equivalent call inferred from this helper
		local keys = Cryo.Dictionary.keys(p)
		return Requests.GetUserProfileCTA(keys, p2):andThen(function(p)
			local components = {}
			if p.responseBody and p.responseBody.profiles then
				for _, key in keys do
					local text = tostring(key)
					local profile = p.responseBody.profiles[text]
					components[text] = profile and profile.components and profile.components[component] or {}

					if FFlagProfileCTAHydratePresenceFromMetadata and flag then
						hydratePresenceFromProfileMetadata(text, profile and profile.metadata)
					end
				end
			end
			return components
		end)
	end

	local dataResolver = createDataResolver({
		cache = dataCache,
		queueProcessDelaySec = fn(), -- inferred equivalent call
		requestBatchSize = 25,
		fetchFn = function(p)
			if FFlagJoinabilityCTARefactor then
				return fetchComponent(p, v, component, true)
			end

			local keys = Cryo.Dictionary.keys(p)
			return Requests.GetUserProfileCTA(keys, if FFlagUserListActionsV2 then list2 else nil)
				:andThen(function(p)
					local actions = {}
					if p.responseBody and p.responseBody.profiles then
						for _, key in keys do
							local text = tostring(key)
							local profile = p.responseBody.profiles[text]
							actions[text] = profile and profile.components and profile.components.Actions or {}

							if FFlagProfileCTAHydratePresenceFromMetadata then
								hydratePresenceFromProfileMetadata(text, profile and profile.metadata)
							end
						end
					end
					return actions
				end)
				:catch(function(_)
					return {}
				end)
		end,
	})

	local dataResolver2 = if FFlagJoinabilityCTARefactor
		then createDataResolver({
			cache = dataCache2,
			queueProcessDelaySec = queueProcessDelaySec,
			requestBatchSize = 25,
			replaceItems = true,
			logError = function(message)
				result:warning(`Failed to fetch JoinUserActions: {tostring(message)}`)
			end,
			fetchFn = function(p)
				local component = fetchComponent(p, list3, list3[1].component, true) -- inferred equivalent call

				local JoinUserActionsTelemetry = require(DataHydration.Profile.JoinUserActionsTelemetry)

				return component:andThen(function(p)
					JoinUserActionsTelemetry.logFetchResult("Success")
					return p
				end)
					:catch(function(err)
						JoinUserActionsTelemetry.logFetchResult("Failed")
						return Promise.reject(err)
					end)
			end,
		})
		else nil

	local function getCTA(p: string, flag: boolean?)
		local fn2
		if flag ~= nil then
			local flag2 = flag == true
			fn2 = function(_): boolean
				return flag2
			end
		end
		return dataResolver.getAndFetchItem(p, fn2)
	end

	local function getBatchCTAs(keys, dict)
		local fn2
		if dict then
			local i = 0
			fn2 = function(_): boolean
				i += 1
				local key = keys[i]
				if key then
					return dict[key] == true
				end
				return false
			end
		end
		return dataResolver.getAndFetchItems(keys, fn2)
	end

	local getJoinUserActions = if FFlagJoinabilityCTARefactor
		then function(p: string, flag: boolean?)
			local fn2
			if flag ~= nil then
				local flag2 = flag == true
				fn2 = function(_): boolean
					return flag2
				end
			end
			return dataResolver2.getAndFetchItem(p, fn2)
		end
		else nil

	local function clear()
		dataCache.clear()
		dataResolver.clear()
		if FFlagJoinabilityCTARefactor then
			dataCache2.clear()
			dataResolver2.clear()
		end
	end

	local function dispose()
		dataResolver.dispose()
		if FFlagJoinabilityCTARefactor then
			dataResolver2.dispose()
		end
	end

	return {
		getCTA = getCTA,
		getBatchCTAs = getBatchCTAs,
		getJoinUserActions = getJoinUserActions,
		clear = clear,
		dispose = dispose,
	}
end

return createProfileCTAStore