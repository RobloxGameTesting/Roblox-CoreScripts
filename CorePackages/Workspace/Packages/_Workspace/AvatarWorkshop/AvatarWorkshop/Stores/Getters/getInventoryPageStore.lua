local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local createInventoryPageStore = require(AvatarWorkshop.Stores.Creators.createInventoryPageStore)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)

local inventoryPageStores = {}

local function getInventoryPageStore(key)
	if inventoryPageStores[key] then
		return inventoryPageStores[key]
	end

	inventoryPageStores[key] = createInventoryPageStore(key)
	return inventoryPageStores[key]
end

return getInventoryPageStore