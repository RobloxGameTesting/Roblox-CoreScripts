local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local HttpClient = require(parent.HttpClient)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local userSettingsRequests = require(script.Parent.userSettingsRequests)
local UserSettingsStoreTypes = require(script.Parent.UserSettingsStoreTypes)

local function resolveLocalUserId(p) -- 2 equivalent calls inferred from this helper
	return LocalUserIdStore.getCurrentUserId(p)
end

local function createUserSettingsStore(options)
	local options2 = options or {}
	local v = { network = options2.network }

	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		fetchFn = function(_: string, _)
			return userSettingsRequests.fetchSettingsAndOptions(v)
		end,
	})

	local function getAndFetchUserSettings(p) -- 1 equivalent call inferred from this helper
		return dataResolver.getAndFetchItem(resolveLocalUserId(p))
	end

	local function getUserSettings(p) -- 2 equivalent calls inferred from this helper
		return dataResolver.getCachedItem(resolveLocalUserId(p))
	end

	local function fetchUserSettings() -- 1 equivalent call inferred from this helper
		return dataResolver.fetchItem(resolveLocalUserId(false))
	end

	local function getAccountTheme(p) -- 1 equivalent call inferred from this helper
		local data = getUserSettings(p).data(p) -- inferred equivalent call
		local accountTheme = data and data.accountTheme
		return accountTheme and accountTheme.currentValue
	end

	local function getAndFetchAccountTheme(p)
		local data = getAndFetchUserSettings(p).data(p) -- inferred equivalent call
		local accountTheme = data and data.accountTheme
		return accountTheme and accountTheme.currentValue
	end

	local function getAccountThemeStatus(p)
		return getUserSettings(p).status(p) -- inferred equivalent call
	end

	local function writeAccountThemeToCache(localUserId: string, currentValue: string) -- 2 equivalent calls inferred from this helper
		dataCache.updateItem(localUserId, {
			accountTheme = { currentValue = currentValue },
		})
	end

	local function updateAccountTheme(accountTheme: string)
		local localUserId = resolveLocalUserId(false) -- inferred equivalent call
		local accountTheme2 = getAccountTheme(false) -- inferred equivalent call
		writeAccountThemeToCache(localUserId, accountTheme) -- inferred equivalent call

		return userSettingsRequests.postUserSettings({ accountTheme = accountTheme }, v)
			:catch(function(err)
				if resolveLocalUserId(false) ~= localUserId then -- inferred equivalent call
					return Promise.reject(err)
				end

				if accountTheme2 ~= nil then
					writeAccountThemeToCache(localUserId, accountTheme2) -- inferred equivalent call
				else
					fetchUserSettings() -- inferred equivalent call
				end

				return Promise.reject(err)
			end)
	end

	return {
		getAndFetchUserSettings = getAndFetchUserSettings,
		getUserSettings = getUserSettings,
		fetchUserSettings = fetchUserSettings,
		getAccountTheme = getAccountTheme,
		getAndFetchAccountTheme = getAndFetchAccountTheme,
		getAccountThemeStatus = getAccountThemeStatus,
		updateAccountTheme = updateAccountTheme,
		clear = dataResolver.clear,
		dispose = dataResolver.dispose,
	}
end

return createUserSettingsStore