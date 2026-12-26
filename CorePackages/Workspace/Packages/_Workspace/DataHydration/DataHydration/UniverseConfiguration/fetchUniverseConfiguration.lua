local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local UniverseConfigurationStoreTypes = require(script.Parent.UniverseConfigurationStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function summaryUrl(p: string, p2: number): string -- 1 equivalent call inferred from this helper
	return ("%s/v1/universes/%d"):format(p, p2)
end

local function configurationUrl(p: string, p2: number): string -- 1 equivalent call inferred from this helper
	return ("%s/v1/universes/%d/configuration"):format(p, p2)
end

local function patchConfigurationUrl(p: string, p2: number): string -- 1 equivalent call inferred from this helper
	return ("%s/v2/universes/%d/configuration"):format(p, p2)
end

local function teamCreateUrl(p: string, p2: number): string -- 2 equivalent calls inferred from this helper
	return ("%s/v1/universes/%d/teamcreate"):format(p, p2)
end

local function resolveBase(options) -- 5 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network, options2.baseUrl or UrlBase.new("develop")
end

local function resolveMutatingNetwork(options) -- 2 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
end

local FetchUniverseConfiguration = {}

function FetchUniverseConfiguration.fetchSummary(p: number, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = summaryUrl(v, p), -- inferred equivalent call
		analyticsKey = "universe-configuration.get-summary",
		legacy = true,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchUniverseConfiguration.fetchConfiguration(p: number, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = configurationUrl(v, p), -- inferred equivalent call
		analyticsKey = "universe-configuration.get-configuration",
		legacy = true,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchUniverseConfiguration.patchConfiguration(p: number, body, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "PATCH",
		url = patchConfigurationUrl(v, p), -- inferred equivalent call
		body = body,
		analyticsKey = "universe-configuration.patch-configuration",
		legacy = true,
		decode = function(state)
			if state.studioAccessToApisAllowed ~= nil then
				state.isStudioAccessToApisAllowed = state.studioAccessToApisAllowed
			end
			return state
		end,
	})
	return asPromise(fetched)
end

function FetchUniverseConfiguration.fetchTeamCreate(p: number, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = base,
		method = "GET",
		url = teamCreateUrl(v, p), -- inferred equivalent call
		analyticsKey = "universe-configuration.get-team-create",
		legacy = true,
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchUniverseConfiguration.setTeamCreate(p: number, isEnabled: boolean, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "PATCH",
		url = teamCreateUrl(v, p), -- inferred equivalent call
		body = { isEnabled = isEnabled },
		analyticsKey = "universe-configuration.set-team-create",
		legacy = true,
		decode = function(_)
			return { isEnabled = isEnabled }
		end,
	})
	return asPromise(fetched)
end

return FetchUniverseConfiguration