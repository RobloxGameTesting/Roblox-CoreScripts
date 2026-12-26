local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)

local function getQuery(p)
	if p.assetTypes then
		local assetTypeIds = table.create(#p.assetTypes)
		for _, assetType in p.assetTypes do
			table.insert(assetTypeIds, assetType.Value)
		end
		return { assetTypeIds = assetTypeIds }
	elseif p.outfitInventoryTypes then
		return { outfitInventoryTypes = table.clone(p.outfitInventoryTypes) }
	end
	return nil
end

local function createInventoryPageStore(name, p)
	local v = p or AvatarInventory.getAvatarInventoryStore(false)
	local query = getQuery(name)

	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal(false)
	local signal3, fn3 = createSignal(false)
	local signal4, fn4 = createSignal(false)
	local signal5, fn5 = createSignal(false)
	local signal6, fn6 = createSignal(false)

	local nextPageToken

	local count = 0

	local flag = false
	local set = {}

	local function applyPage(p)
		nextPageToken = p.nextPageToken
		fn3(true)
		fn4(p.nextPageToken == nil)
		local v = flag
		flag = false
		if v then
			set = {}
		end
		local clone = if v then {} else table.clone(signal(false))
		for _, item in p.items do
			local text = `{item.itemType}:{item.itemId}`
			if not set[text] then
				set[text] = true
				table.insert(clone, item)
			end
		end

		if v or #p.items > 0 then
			fn(clone)
		end
	end

	local function fetchNextPage()
		if signal5(false) or signal4(false) then
			return
		end

		if not query then
			warn("createInventoryPageStore: pageData must specify assetTypes or outfitInventoryTypes")
			return
		end

		fn5(true)
		fn6(false)

		local thisCount = count

		v.fetchPage(query, nextPageToken)
			:andThen(function(p)
				if thisCount == count then
					applyPage(p)
				end
			end)
			:catch(function(err)
				if thisCount ~= count then
					return
				end

				local v = if typeof(err) == "table" then err.errorMessage else err
				warn("createInventoryPageStore: avatar-inventory fetch failed:", v)
				fn6(true)
			end)
			:finally(function()
				if thisCount ~= count then
					return
				end
				fn2(true)
				fn5(false)
			end)
	end

	local function refresh()
		count += 1
		nextPageToken = nil
		flag = true
		fn4(false)
		if FFlagAXAvatarWorkshopPinning then
			fn5(false)
			fn6(false)
		else
			fn6(false)
			fn5(false)
		end
		fetchNextPage()
	end

	local function getItem(p)
		if p.itemType == "Outfit" then
			return v.getOutfit(p.itemId).data(false)
		end
		return v.getAsset(p.itemId).data(false)
	end

	return {
		getEntries = signal,
		getDidInitialFetch = signal2,
		getHasLoadedPage = signal3,
		getLastPageReached = signal4,
		getIsFetching = signal5,
		getHasFetchError = signal6,
		fetchNextPage = fetchNextPage,
		refresh = refresh,
		getItem = getItem,
	}
end

return createInventoryPageStore