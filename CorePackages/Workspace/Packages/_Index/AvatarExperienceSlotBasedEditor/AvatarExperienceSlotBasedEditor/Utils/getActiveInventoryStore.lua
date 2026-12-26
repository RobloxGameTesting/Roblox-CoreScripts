local createAvatarEditorStores = require(script.Parent.Parent.Stores.createAvatarEditorStores)
local createCategoryInventoryStore = require(script.Parent.Parent.Stores.createCategoryInventoryStore)

local function getActiveInventoryStore(p, key: string, flag: boolean)
	local searchInventoryStores = p.searchInventoryStores
	if flag and searchInventoryStores and searchInventoryStores[key] then
		return searchInventoryStores[key]
	end
	return p.categoryInventoryStores[key]
end

return getActiveInventoryStore