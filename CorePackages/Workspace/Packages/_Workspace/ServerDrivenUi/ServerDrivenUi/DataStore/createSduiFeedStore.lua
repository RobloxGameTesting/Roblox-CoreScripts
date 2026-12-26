local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local Signals = require(parent.Signals)
local SduiFeedStoreTypes = require(ServerDrivenUi.DataStore.SduiFeedStoreTypes)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local FFlagLuaAppRfySignalApportioning = require(parent.SharedFlags).FFlagLuaAppRfySignalApportioning
local defineFastFlag = game:DefineFastFlag("LuaAppNilApportionedItems", false)

local FFlagLuaAppAddRequestIdToRfySignalApportioning = require(parent.SharedFlags).FFlagLuaAppAddRequestIdToRfySignalApportioning

local defineFastInt = game:DefineFastInt("SduiCreateSduiFeedStoreLogDelayMs", 1000)
local duration = defineFastInt / 1000

local function createSduiFeedStore()
	local valuesByKey = {}

	local dict = {}

	local dict2 = {}

	local signal, fn = Signals.createSignal({})
	local signal2, fn2 = Signals.createSignal(0)

	local signal3, fn3 = Signals.createSignal({})

	local function createItemCollectionSignal(key: string, p) -- 2 equivalent calls inferred from this helper
		local signal, set = Signals.createSignal(p)
		valuesByKey[key] = {
			get = signal,
			set = set,
		}
		return valuesByKey[key]
	end

	local function getItemCollection(key: string, flag: boolean?)
		local v = valuesByKey[key]
		if v == nil then
			if flag then
				v = createItemCollectionSignal(key) -- inferred equivalent call
			else
				error(`createSduiFeedStore missing item collection for feedItemKey {key}`)
			end
		end
		return v.get
	end

	local function getFirstItemCollectionWithFilter(callback)
		for _, value in valuesByKey do
			if callback(value.get(false)) then
				return value.get
			end
		end

		return nil
	end

	local function setItemCollections(itemCollections)
		for k, itemCollection in itemCollections do
			if valuesByKey[k] then
				valuesByKey[k].set(itemCollection)
			else
				createItemCollectionSignal(k, itemCollection) -- inferred equivalent call
			end
		end
	end

	local setApportioningData, updateApportioningCapacity, getSingleGridApportioningMetadata
	local getApportionedItems
	if FFlagLuaAppRfySignalApportioning then
		local fn4 = if FFlagLuaAppAddRequestIdToRfySignalApportioning
			then function(p: string, p2: string?): string
				if p2 then
					return p .. "_" .. p2
				end

				return p
			end
			else nil

		local function createApportioningDataSignals(key: string, p, p2: string?)
			local currentKey = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(key, p2) else key

			local signal, setItems = Signals.createSignal(p.items)

			local signal4, setGridApportioningMetadata = Signals.createSignal(p.gridApportioningMetadata)

			local v = {
				getItems = signal,
				setItems = setItems,
				getGridApportioningMetadata = signal4,
				setGridApportioningMetadata = setGridApportioningMetadata,
				scheduledCapacityUpdates = {},
				isCapacityUpdateScheduled = false,
				capacityUpdateCoroutine = nil,
			}

			local signal5, set = Signals.createSignal(v)

			dict[currentKey] = { get = signal5, set = set }

			if FFlagLuaAppAddRequestIdToRfySignalApportioning then
				local previousKey = dict2[key] and dict2[key].previousKey
				local currentKey2 = dict2[key] and dict2[key].currentKey

				if previousKey then
					dict[previousKey] = nil
				end

				dict2[key] = {
					previousKey = currentKey2,
					currentKey = currentKey,
				}
			end
		end

		local function fn5(p: string, p2: string?)
			local key = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(p, p2) else p

			if not dict[key] then
				createApportioningDataSignals(
					p,
					{ items = {}, gridApportioningMetadata = {} },
					if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
				)
			end
			return dict[key].get
		end

		function setApportioningData(apportioningData, apportioningData2: string?)
			for k, item in apportioningData do
				local key = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(k, apportioningData2) else k

				if dict[key] then
					local result = dict[key].get(false)

					result.setItems(item.items)
					result.setGridApportioningMetadata(item.gridApportioningMetadata)
					result.scheduledCapacityUpdates = {}
					result.isCapacityUpdateScheduled = false
					if result.capacityUpdateCoroutine then
						task.cancel(result.capacityUpdateCoroutine)
						result.capacityUpdateCoroutine = nil
					end
				else
					createApportioningDataSignals(
						k,
						item,
						if FFlagLuaAppAddRequestIdToRfySignalApportioning then apportioningData2 else nil
					)
				end
			end
		end

		local function updateGridApportioningMetadata(p: string, p2: string?)
			local result = fn5(
				p,
				if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
			)(false)

			local gridApportioningMetadata = result.getGridApportioningMetadata(false)
			local scheduledCapacityUpdates = result.scheduledCapacityUpdates

			if #gridApportioningMetadata == 0 then
				local apportioningKey = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(p, p2) else p

				task.delay(duration, function()
					local result = dict[apportioningKey].get(false)

					local gridApportioningMetadata = result and result.getGridApportioningMetadata(false) or {}
					if #gridApportioningMetadata == 0 then
						DiscoveryEventErrorLogger.reportError(
							"ApportioningEmptyGridMetadata",
							`Apportioning grid metadata is empty for {apportioningKey} in updateGridApportioningMetadata`,
							{ apportioningKey = apportioningKey }
						)
					end
				end)

				return
			end

			local startingItemIndex = 1
			local gridApportioningMetadata2 = {}

			for _, value in gridApportioningMetadata do
				local capacity
				if scheduledCapacityUpdates[value.sortIndex] then
					capacity = scheduledCapacityUpdates[value.sortIndex]
				else
					capacity = value.capacity
				end

				table.insert(gridApportioningMetadata2, {
					sortIndex = value.sortIndex,
					startingItemIndex = startingItemIndex,
					capacity = capacity,
				})

				startingItemIndex += capacity
			end

			result.setGridApportioningMetadata(gridApportioningMetadata2)
		end

		function updateApportioningCapacity(p: string, key: number, scheduledCapacityUpdate: number, p2: string?)
			local result = fn5(
				p,
				if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
			)(false)

			result.scheduledCapacityUpdates[key] = scheduledCapacityUpdate

			if not result.isCapacityUpdateScheduled then
				result.isCapacityUpdateScheduled = true
				result.capacityUpdateCoroutine = task.defer(function()
					updateGridApportioningMetadata(
						p,
						if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
					)
					result.scheduledCapacityUpdates = {}
					result.isCapacityUpdateScheduled = false
					result.capacityUpdateCoroutine = nil
				end)
			end
		end

		function getSingleGridApportioningMetadata(p: string, sortIndex: number, p2: string?)
			return Signals.createComputed(function(p3)
				local result = fn5(
					p,
					if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
				)(p3)

				local gridApportioningMetadata = result.getGridApportioningMetadata(p3)

				if #gridApportioningMetadata == 0 then
					task.delay(duration, function()
						local apportioningKey = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(p, p2) else p

						local result = dict[apportioningKey].get(false)

						local gridApportioningMetadata = result and result.getGridApportioningMetadata(false) or {}
						if #gridApportioningMetadata == 0 then
							DiscoveryEventErrorLogger.reportError(
								"ApportioningEmptyGridMetadata",
								`Apportioning grid metadata is empty for {apportioningKey} in getSingleGridApportioningMetadata`,
								{ apportioningKey = apportioningKey, sortIndex = sortIndex }
							)
						end
					end)

					return nil
				end

				for _, value in gridApportioningMetadata do
					if value.sortIndex == sortIndex then
						return value
					end
				end

				return nil
			end)
		end

		function getApportionedItems(p: string, sortIndex: number, p2: string?)
			return Signals.createComputed(function(p3)
				local result = fn5(
					p,
					if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
				)(p3)

				local items = result.getItems(p3)
				local result2 = getSingleGridApportioningMetadata(
					p,
					sortIndex,
					if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
				)(p3)

				if #items == 0 and #result.getGridApportioningMetadata(false) == 0 then
					local apportioningKey = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(p, p2) else p

					task.delay(duration, function()
						local result = dict[apportioningKey].get(false)
						local items = result and result.getItems(false) or {}

						local gridApportioningMetadata = result and result.getGridApportioningMetadata(false) or {}
						if #items == 0 and #gridApportioningMetadata == 0 then
							DiscoveryEventErrorLogger.reportError(
								"ApportioningEmptyData",
								`All apportioning data is empty for {apportioningKey} in getApportionedItems`,
								{ apportioningKey = apportioningKey, sortIndex = sortIndex }
							)
						end
					end)

					return if defineFastFlag then nil else {}
				end

				if not result2 then
					local availableSortIndices

					task.delay(duration, function()
						local apportioningKey = if FFlagLuaAppAddRequestIdToRfySignalApportioning then fn4(p, p2) else p

						if not getSingleGridApportioningMetadata(
							p,
							sortIndex,
							if FFlagLuaAppAddRequestIdToRfySignalApportioning then p2 else nil
						)(false) then
							local result = dict[apportioningKey].get(false)

							local gridApportioningMetadata = result and result.getGridApportioningMetadata(false) or {}
							local sortIndexes = {}
							for _, value in gridApportioningMetadata do
								table.insert(sortIndexes, value.sortIndex)
							end
							availableSortIndices = if #sortIndexes > 0 then table.concat(sortIndexes, ",") else "none"

							DiscoveryEventErrorLogger.reportError(
								"ApportioningSortIndexNotFound",
								`Sort index {sortIndex} not found in apportioning data for {apportioningKey}`,
								{
									apportioningKey = apportioningKey,
									sortIndex = sortIndex,
									availableSortIndices = availableSortIndices,
								}
							)
						end
					end)
					return {}
				end

				local startingItemIndex = result2.startingItemIndex
				local limit = math.min(startingItemIndex + result2.capacity - 1, #items)
				local result3 = {}

				for i = startingItemIndex, limit do
					table.insert(result3, items[i])
				end

				return result3
			end)
		end
	end

	local function updateData(data, p: string?)
		if data.templates then
			fn(data.templates)
		end
		if data.dataUpdatedTimestamp then
			fn2(data.dataUpdatedTimestamp)
		end
		if data.itemCollections then
			setItemCollections(data.itemCollections)
			local keys = {}
			for key in data.itemCollections do
				table.insert(keys, key)
			end
			fn3(keys)
		end
		if FFlagLuaAppRfySignalApportioning and data.apportioningData then
			setApportioningData(
				data.apportioningData,
				if FFlagLuaAppAddRequestIdToRfySignalApportioning then p else nil
			)
		end
	end

	return {
		getFirstItemCollectionWithFilter = getFirstItemCollectionWithFilter,
		getItemCollection = getItemCollection,
		getTemplates = signal,
		getDataUpdatedTimestamp = signal2,
		getItemCollectionKeys = signal3,
		updateApportioningCapacity = if FFlagLuaAppRfySignalApportioning then updateApportioningCapacity else nil,

		getSingleGridApportioningMetadata =
			if FFlagLuaAppRfySignalApportioning then getSingleGridApportioningMetadata else nil,

		getApportionedItems = if FFlagLuaAppRfySignalApportioning then getApportionedItems else nil,
		updateData = updateData,
	}
end

return createSduiFeedStore