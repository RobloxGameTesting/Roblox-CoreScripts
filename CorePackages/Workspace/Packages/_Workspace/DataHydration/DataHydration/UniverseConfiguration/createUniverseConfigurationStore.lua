local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local HttpClient = require(parent.HttpClient)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchUniverseConfiguration = require(script.Parent.fetchUniverseConfiguration)
local getPrivacyTypeForAudiences = require(script.Parent.getPrivacyTypeForAudiences)
local UniverseConfigurationStoreTypes = require(script.Parent.UniverseConfigurationStoreTypes)

local function createUniverseConfigurationStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }
	local generation = 0
	local dict = {}

	local singleEntityResolver = createSingleEntityResolver(function(key: number)
		generation += 1
		local currentGeneration = generation
		return fetchUniverseConfiguration.fetchSummary(key, v):andThen(function(p)
			local entry = dict[key]
			if entry == nil then
				return p
			end
			if currentGeneration <= entry.generation then
				return Cryo.Dictionary.join(p, entry.patch)
			end

			dict[key] = nil
			return p
		end)
	end)
	local singleEntityResolver2 = createSingleEntityResolver(function(p: number)
		return fetchUniverseConfiguration.fetchConfiguration(p, v)
	end)
	local singleEntityResolver3 = createSingleEntityResolver(function(p: number)
		return fetchUniverseConfiguration.fetchTeamCreate(p, v)
	end)

	local function getSummaryPatch(data)
		local v = {}
		if data.name ~= nil then
			v.name = data.name
		end
		if data.description ~= nil then
			v.description = data.description
		end
		if data.isArchived ~= nil then
			v.isArchived = data.isArchived
		end
		if data.audiences ~= nil then
			v.audiences = data.audiences
			v.privacyType = getPrivacyTypeForAudiences(data.audiences)
		end

		if next(v) == nil then
			return nil
		end

		return v
	end

	local function updateConfiguration(p: number, p2)
		local data = singleEntityResolver2.get(p).data(false)
		if data == nil then
			return
		end

		local joined = Cryo.Dictionary.join(data, p2)
		singleEntityResolver2.update(p, joined)
	end

	local function updateSummary(key: number, summaryPatch) -- 1 equivalent call inferred from this helper
		local data = singleEntityResolver.get(key).data(false)
		if data == nil then
			return
		end

		local joined = Cryo.Dictionary.join(data, summaryPatch)
		singleEntityResolver.update(key, joined)
	end

	local function refreshSummary(p: number)
		return fetchUniverseConfiguration.fetchSummary(p, v):andThen(function(p2)
			singleEntityResolver.cache.replaceItem(tostring(p), p2)
			return p2
		end)
	end

	local function refreshConfiguration(p: number)
		return fetchUniverseConfiguration.fetchConfiguration(p, v)
			:andThen(function(p2)
				singleEntityResolver2.cache.replaceItem(tostring(p), p2)
				return p2
			end)
	end

	local function patchConfiguration(key: number, data)
		return fetchUniverseConfiguration.patchConfiguration(key, data, v)
			:andThen(function(p)
				singleEntityResolver2.update(key, p)
				singleEntityResolver2.update(key, data)

				local summaryPatch = getSummaryPatch(data)
				if summaryPatch ~= nil and singleEntityResolver.get(key).data(false) ~= nil then
					dict[key] = {
						generation = generation,
						patch = summaryPatch,
					}
					updateSummary(key, summaryPatch) -- inferred equivalent call
				end

				return (singleEntityResolver2.get(key).data(false))
			end)
	end

	local function setTeamCreate(p: number, teamCreate: boolean)
		return fetchUniverseConfiguration.setTeamCreate(p, teamCreate, v):andThen(function(p2)
			singleEntityResolver3.update(p, p2)
			return p2
		end)
	end

	local function clear()
		generation = 0
		dict = {}
		singleEntityResolver.clear()
		singleEntityResolver2.clear()
		singleEntityResolver3.clear()
	end

	local function dispose()
		singleEntityResolver.dispose()
		singleEntityResolver2.dispose()
		singleEntityResolver3.dispose()
	end

	return {
		getSummary = singleEntityResolver.get,
		fetchSummary = singleEntityResolver.fetch,
		refreshSummary = refreshSummary,
		getAndFetchSummary = singleEntityResolver.getAndFetch,
		updateSummary = updateSummary,
		getConfiguration = singleEntityResolver2.get,
		fetchConfiguration = singleEntityResolver2.fetch,
		refreshConfiguration = refreshConfiguration,
		getAndFetchConfiguration = singleEntityResolver2.getAndFetch,
		updateConfiguration = updateConfiguration,
		patchConfiguration = patchConfiguration,
		getTeamCreate = singleEntityResolver3.get,
		fetchTeamCreate = singleEntityResolver3.fetch,
		getAndFetchTeamCreate = singleEntityResolver3.getAndFetch,
		setTeamCreate = setTeamCreate,
		clear = clear,
		dispose = dispose,
	}
end

return createUniverseConfigurationStore