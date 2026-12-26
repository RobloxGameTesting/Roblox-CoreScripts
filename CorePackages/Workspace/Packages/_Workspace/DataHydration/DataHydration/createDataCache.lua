local Players = game:GetService("Players")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local DataStatus = DataHydrationTypes.DataStatus
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local getLocalPlayerUserId = DataHydrationUtils.getLocalPlayerUserId
local observeLocalPlayerUserId = DataHydrationUtils.observeLocalPlayerUserId
local SharedFlags = require(parent.SharedFlags)
local FFlagDataHydrationAccountReset = SharedFlags.FFlagDataHydrationAccountReset
local FFlagDataHydrationStaleTime = SharedFlags.FFlagDataHydrationStaleTime
local FFlagSduiReleaseSearchResultsPageState = SharedFlags.FFlagSduiReleaseSearchResultsPageState

local FFlagDataHydrationPreserveIncompleteCatalogResults = require(DataHydration.Flags.FFlagDataHydrationPreserveIncompleteCatalogResults)

local defineFastInt = game:DefineFastInt("LuaAppDefaultDataTtlSec", 3600)

local defineFastInt2 = game:DefineFastInt("LuaAppDefaultFailedDataTtlSec", 60)

local function createDataCache(p: number?, p2: number?, data)
	local v = p or defineFastInt
	local v2 = p2 or defineFastInt2
	local sanitizeItem = if data then data.sanitizeItem else nil

	local ttlSecondsForItem =
		if FFlagDataHydrationPreserveIncompleteCatalogResults and data then data.ttlSecondsForItem else nil

	local valuesByKey = {}
	local dict = {}
	local dict2 = {}
	local dict3 = {}

	local nows = {}

	local function expiryFor(p, endTime: number) -- 4 equivalent calls inferred from this helper
		return if ttlSecondsForItem then os.clock() + (ttlSecondsForItem(p) or v) else endTime
	end

	local function getOrCreateSignals(key: string)
		if valuesByKey[key] == nil or dict[key] == nil then
			valuesByKey[key] = {}
			valuesByKey[key].data, dict[key] = Signals.createSignal(nil)
			valuesByKey[key].status, dict2[key] = Signals.createSignal(DataStatus.NotReady)
		end
		return valuesByKey[key], dict[key]
	end

	local function getItem(key: string, callback, p: number?)
		local signals = getOrCreateSignals(key)

		if FFlagDataHydrationStaleTime and p ~= nil then
			local data = signals.data(false)
			if signals.status(false) ~= DataStatus.Failed then
				local now = nows[key]
				local flag = data ~= nil and now ~= nil and os.clock() - now < p
				if flag and callback then
					return signals, callback(data)
				end
				return signals, not flag
			end
		end

		local result = true
		local entry = dict3[key]
		if entry and os.clock() < dict3[key] then
			local data = signals.data(false)
			local status = signals.status(false)
			if data ~= nil or status == DataStatus.Failed then
				if callback then
					result = callback(data)
				else
					result = false
				end
			end
		end

		return signals, result
	end

	local function getItems(items, callback, p: number?)
		local result = {}
		local dict = {}
		if not items then
			return result, dict
		end

		for _, item in items do
			result[item], dict[item] = getItem(item, callback, p)
		end

		return result, dict
	end

	local function replaceItems(items)
		local now = os.clock()
		local endTime = now + v
		local function batchUpdate()
			for k, item in items do
				local _, fn = getOrCreateSignals(k)
				fn(if sanitizeItem then sanitizeItem(item) else item)
				dict2[k](DataStatus.Ready)
				dict3[k] = expiryFor(item, endTime) -- inferred equivalent call
				if FFlagDataHydrationStaleTime then
					nows[k] = now
				end
			end
		end
		SignalsExperimental.batch(batchUpdate)
	end

	local function updateItems(items, flag: boolean?)
		local now = os.clock()
		local endTime = now + v
		local function batchUpdate()
			for k, item in items do
				local signals, fn = getOrCreateSignals(k)
				local data = signals.data(false)

				local v
				if data and type(data) == "table" and type(item) == "table" then
					v = Cryo.Dictionary.join(data, item)
				else
					v = item
				end

				fn(if sanitizeItem then sanitizeItem(v) else v)

				dict2[k](DataStatus.Ready)
				if flag ~= false then
					dict3[k] = expiryFor(v, endTime) -- inferred equivalent call
					if FFlagDataHydrationStaleTime then
						nows[k] = now
					end
				end
			end
		end

		SignalsExperimental.batch(batchUpdate)
	end

	local function updateItem(key: string, p, flag: boolean?)
		local signals, fn = getOrCreateSignals(key)
		local data = signals.data(false)

		local v3
		if data and type(data) == "table" and type(p) == "table" then
			v3 = Cryo.Dictionary.join(data, p)
		else
			v3 = p
		end

		fn(if sanitizeItem then sanitizeItem(v3) else v3)

		dict2[key](DataStatus.Ready)
		if flag ~= false then
			dict3[key] = expiryFor(v3, os.clock() + v) -- inferred equivalent call
			if FFlagDataHydrationStaleTime then
				nows[key] = os.clock()
			end
		end
	end

	local function replaceItem(key: string, p)
		local _, fn = getOrCreateSignals(key)
		fn(if sanitizeItem then sanitizeItem(p) else p)

		dict2[key](DataStatus.Ready)
		dict3[key] = expiryFor(p, os.clock() + v) -- inferred equivalent call
		if FFlagDataHydrationStaleTime then
			nows[key] = os.clock()
		end
	end

	local function resetFailedItem(key: string) -- 1 equivalent call inferred from this helper
		local value = valuesByKey[key]
		if value and value.status(false) == DataStatus.Failed then
			dict2[key](DataStatus.NotReady)
		end
	end

	local function resetFailedItems(items)
		for _, item in items do
			resetFailedItem(item) -- inferred equivalent call
		end
	end

	local function markItemsAsFailed(items)
		local endTime = os.clock() + v2
		local function batchUpdate()
			for _, item in items do
				if dict2[item] then
					dict2[item](DataStatus.Failed)
				end
				dict3[item] = endTime
			end
		end
		SignalsExperimental.batch(batchUpdate)
	end

	local function releaseEntries()
		dict3 = {}
		if FFlagDataHydrationStaleTime then
			nows = {}
		end
		valuesByKey = {}
		dict = {}
		dict2 = {}
	end

	local function removeItem(key: string)
		valuesByKey[key] = nil
		dict[key] = nil
		dict2[key] = nil
		dict3[key] = nil
		nows[key] = nil
	end

	local function invalidateEntries() -- 1 equivalent call inferred from this helper
		SignalsExperimental.batch(function()
			table.clear(dict3)
			if FFlagDataHydrationStaleTime then
				table.clear(nows)
			end
			for k in valuesByKey do
				dict[k](nil)
				dict2[k](DataStatus.NotReady)
			end
		end)
	end

	local function clear() -- 3 equivalent calls inferred from this helper
		if FFlagDataHydrationAccountReset then
			invalidateEntries() -- inferred equivalent call
		else
			releaseEntries()
		end
	end

	local localPlayerUserId = getLocalPlayerUserId()
	local localPlayerChangedConnection
	local fn
	if FFlagDataHydrationAccountReset then
		local v3 = not data or data.observeLocalUser == nil or data.observeLocalUser
		if v3 then
			fn = observeLocalPlayerUserId(function(p)
				localPlayerUserId = p
				clear() -- inferred equivalent call
			end)
		end
	else
		localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
			local localPlayerUserId2 = getLocalPlayerUserId()
			if localPlayerUserId2 ~= localPlayerUserId then
				localPlayerUserId = localPlayerUserId2
				clear() -- inferred equivalent call
			end
		end)
	end

	local function dispose()
		if FFlagDataHydrationAccountReset then
			if fn then
				fn()
				fn = nil
			end
			releaseEntries()
		else
			if localPlayerChangedConnection then
				localPlayerChangedConnection:Disconnect()
				localPlayerChangedConnection = nil
			end
			clear() -- inferred equivalent call
		end
	end

	return {
		getItem = getItem,
		getItems = getItems,
		updateItems = updateItems,
		updateItem = updateItem,
		replaceItems = replaceItems,
		replaceItem = replaceItem,
		markItemsAsFailed = markItemsAsFailed,
		resetFailedItem = resetFailedItem,
		resetFailedItems = resetFailedItems,
		removeItem = if FFlagSduiReleaseSearchResultsPageState then removeItem else nil,
		clear = clear,
		dispose = dispose,
	}
end

return createDataCache