local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local Signals = require(parent.Signals)
local createComputed = Signals.createComputed
local createEffect = Signals.createEffect

local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)
local Screens = require(AvatarWorkshop.Navigation.Screens)
local createAvatarStateStore = require(AvatarWorkshop.Stores.Creators.createAvatarStateStore)
local createInventoryPageStore = require(AvatarWorkshop.Stores.Creators.createInventoryPageStore)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local getInventoryPageStore = require(AvatarWorkshop.Stores.Getters.getInventoryPageStore)
local getOutfitAvatarState = require(AvatarWorkshop.Utils.getOutfitAvatarState)
local getOutfitKind = require(AvatarWorkshop.Utils.getOutfitKind)
local isWearingOutfit = require(AvatarWorkshop.Utils.isWearingOutfit)

local function createWornOutfitStore(options)
	local options2 = options or {}
	local avatarStateStore = options2.avatarStateStore or getAvatarStateStore(false)
	local avatarsPageStore = options2.avatarsPageStore
		or getInventoryPageStore(InventoryPagesData[Screens.Inventory.Avatars])
	local inventoryStore = options2.inventoryStore or AvatarInventory.getAvatarInventoryStore(false)

	local computed = createComputed(function(p)
		local avatarState = avatarStateStore.getAvatarState(p)
		if avatarState == nil then
			return nil
		end

		for _, entry in avatarsPageStore.getEntries(p) do
			local data = inventoryStore.getOutfit(entry.itemId).data(p)
			if data and data.outfitDetail and isWearingOutfit(
				getOutfitAvatarState(entry.itemId, data.outfitDetail),
				getOutfitKind(data.itemCategory.itemSubType, data.outfitDetail),
				avatarState
			) then
				return data
			end
		end

		return nil
	end)

	local computed2 = createComputed(function(p)
		local result = {}
		local avatarState = avatarStateStore.getAvatarState(p)
		if avatarState == nil then
			return result
		end

		for _, entry in avatarsPageStore.getEntries(p) do
			local data = inventoryStore.getOutfit(entry.itemId).data(p)
			if data and data.outfitDetail and isWearingOutfit(
				getOutfitAvatarState(entry.itemId, data.outfitDetail),
				getOutfitKind(data.itemCategory.itemSubType, data.outfitDetail),
				avatarState
			) then
				table.insert(result, data)
			end
		end

		return result
	end)

	local computed3 = createComputed(function(p)
		if FFlagAXAvatarWorkshopPinning then
			if avatarStateStore.getAvatarState(p) == nil then
				return false
			end
			return avatarsPageStore.getLastPageReached(p) or avatarsPageStore.getHasFetchError(p)
		end
		return avatarsPageStore.getLastPageReached(p)
	end)

	local currentState
	local function stopFetchingRemainingPages() -- 1 equivalent call inferred from this helper
		if currentState then
			currentState.isFinished = true
			if currentState.dispose then
				currentState.dispose()
			end
			currentState = nil
		end
	end

	local function fetchRemainingPages()
		if currentState and not currentState.isFinished then
			return stopFetchingRemainingPages
		end
		stopFetchingRemainingPages() -- inferred equivalent call

		local state = { isFinished = false, dispose = nil }
		currentState = state

		state.dispose = createEffect(function(p)
			if state.isFinished then
				return
			end

			if avatarStateStore.getAvatarState(p) == nil then
				return
			end
			if computed(p) ~= nil or avatarsPageStore.getLastPageReached(p) then
				state.isFinished = true
				return
			end

			if not avatarsPageStore.getHasFetchError(p) and not avatarsPageStore.getIsFetching(p) then
				avatarsPageStore.fetchNextPage()
			end
		end)
		return stopFetchingRemainingPages
	end

	return {
		getWornOutfits = computed2,
		getWornOutfit = computed,
		getIsSearchComplete = computed3,
		fetchRemainingPages = fetchRemainingPages,
	}
end

return createWornOutfitStore