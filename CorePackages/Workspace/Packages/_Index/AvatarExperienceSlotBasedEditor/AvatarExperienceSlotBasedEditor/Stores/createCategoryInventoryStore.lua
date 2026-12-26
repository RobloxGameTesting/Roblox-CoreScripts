local HttpService = game:GetService("HttpService")
local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local Signals = require(parent.Signals)
local mutedError = require(parent.Loggers).mutedError

local InventoryItemType = require(AvatarExperienceSlotBasedEditor.Enums.InventoryItemType)
local InventoryItemAvailability = require(AvatarExperienceSlotBasedEditor.Enums.InventoryItemAvailability)
local Types = require(script.Parent.Parent.Types)

local FFlagAXInventoryDurablesSupport = require(parent.AvatarExperienceFlags).FFlagAXInventoryDurablesSupport
local FFlagAXBackgroundGeneration = require(parent.AvatarExperienceFlags).FFlagAXBackgroundGeneration
local FFlagAXRefetchInventoryOnUpdate = require(parent.AvatarExperienceFlags).FFlagAXRefetchInventoryOnUpdate
local FFlagAXEnableInventorySearch = require(parent.AvatarExperienceFlags).FFlagAXEnableInventorySearch

local function createCategoryInventoryStore()
	local categoryInventoryStore

	local signal, fn = Signals.createSignal(nil)
	local signal2, fn2 = Signals.createSignal(false)
	local signal3, fn3 = Signals.createSignal(HttpService:GenerateGUID(true))
	local v = if FFlagAXRefetchInventoryOnUpdate then false else nil

	local function startNewSearch()
		categoryInventoryStore.nextPageCursor = nil
		if FFlagAXRefetchInventoryOnUpdate then
			v = false
		end
		fn(nil)
		fn2(false)
		fn3(HttpService:GenerateGUID(true))
	end

	local function startRefresh()
		categoryInventoryStore.nextPageCursor = nil
		v = true
		fn2(false)
		fn3(HttpService:GenerateGUID(true))
	end

	local function removeItems(items)
		local result = signal(false)
		if not result then
			return
		end

		local set = {}
		for _, item in items do
			set[item] = true
		end

		local list = {}
		for _, v in result do
			if not set[v.itemId] then
				list[#list + 1] = v
			end
		end

		if #list == #result then
			return
		end

		fn(if #list > 0 then list else nil)
	end

	local function isRefreshPending(): boolean
		return v == true
	end

	local function addResultsPage(p, p2: string?)
		if FFlagAXRefetchInventoryOnUpdate and p2 ~= nil and p2 ~= signal3(false) then
			return
		end
		if FFlagAXEnableInventorySearch and p2 ~= nil and p2 ~= signal3(false) then
			return
		end

		local v2 = FFlagAXRefetchInventoryOnUpdate and v == true
		if FFlagAXRefetchInventoryOnUpdate then
			v = false
		end

		local v3 = if v2 then nil else signal(false)
		local clone = if v3 then table.clone(v3) else {}

		for _, avatarInventoryItem in p.avatarInventoryItems do
			local inventoryItemType
			if avatarInventoryItem.itemCategory.itemType == Enum.AvatarItemType.Asset.Value then
				inventoryItemType = InventoryItemType.Asset
			elseif avatarInventoryItem.itemCategory.itemType == Enum.AvatarItemType.Bundle.Value then
				inventoryItemType = InventoryItemType.Outfit
			else
				inventoryItemType = InventoryItemType.Unknown
			end
			if inventoryItemType == InventoryItemType.Unknown then
				mutedError(`Unknown item type received from user inventory endpoint: {avatarInventoryItem.itemCategory.itemType}`)
			else
				table.insert(clone, {
					itemId = tostring(avatarInventoryItem.itemId),
					inventoryItemType = inventoryItemType,
					availabilityStatus = avatarInventoryItem.availabilityStatus,
					expirationTime = if FFlagAXInventoryDurablesSupport then avatarInventoryItem.expirationTime else nil,
					isPlusExclusive = if FFlagAXBackgroundGeneration then avatarInventoryItem.isPlusExclusive else nil,
				})
			end
		end

		fn(clone)

		local nextPageToken = p.nextPageToken
		categoryInventoryStore.nextPageCursor = nextPageToken
		if nextPageToken == nil or nextPageToken == "" then
			fn2(true)
		end
	end

	categoryInventoryStore = {
		getItems = signal,
		getHasReachedLastPage = signal2,
		getSearchUuid = signal3,
		nextPageCursor = nil,

		isRefreshPending = isRefreshPending,
		startNewSearch = startNewSearch,
		startRefresh = startRefresh,
		removeItems = removeItems,
		addResultsPage = addResultsPage,
	}

	return categoryInventoryStore
end

return createCategoryInventoryStore