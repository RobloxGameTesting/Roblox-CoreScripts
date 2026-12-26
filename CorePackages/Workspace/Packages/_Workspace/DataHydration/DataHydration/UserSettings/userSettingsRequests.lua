local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local UserSettingsStoreTypes = require(script.Parent.UserSettingsStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function settingsAndOptionsUrl(): string -- 1 equivalent call inferred from this helper
	return `{Http.Url.APIS_URL}user-settings-api/v1/user-settings`
end

local function normalizeCachedUserSettings(currentValues)
	if typeof(currentValues) ~= "table" then
		return {}
	end
	local result = {}
	for k, currentValue in currentValues do
		result[k] = { currentValue = currentValue }
	end
	return result
end

local function settingsUpdateUrl(): string -- 1 equivalent call inferred from this helper
	return `{Http.Url.APIS_URL}user-settings-api/v1/user-settings`
end

local function fetchSettingsAndOptions(p)
	local network = p and p.network or HttpClient.createRequestInternalNetwork()
	local fetched = fetch({
		method = "GET",
		url = settingsAndOptionsUrl(), -- inferred equivalent call
		analyticsKey = "user-settings.settings-and-options.get",
		network = network,
		decode = function(items)
			return normalizeCachedUserSettings(items)
		end,
	})
	return asPromise(fetched)
end

local function postUserSettings(body, userId)
	local network = userId and userId.network or HttpClient.createRequestInternalNetwork()
	local fetched = fetch({
		method = "POST",
		url = settingsUpdateUrl(), -- inferred equivalent call
		body = body,
		analyticsKey = "user-settings.update.post",
		network = withCsrfRetry(network),
		decode = function(_)
			return body
		end,
	})
	return asPromise(fetched)
end

return {
	fetchSettingsAndOptions = fetchSettingsAndOptions,
	postUserSettings = postUserSettings,
}