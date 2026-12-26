local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local FFlagAXEnableInventorySearch = require(parent.AvatarExperienceFlags).FFlagAXEnableInventorySearch

local createCategoryInventoryStore = require(script.Parent.Parent.Stores.createCategoryInventoryStore)
local createInventorySearchStore = require(script.Parent.Parent.Stores.createInventorySearchStore)
local createSortAndFiltersStore = require(script.Parent.Parent.Stores.createSortAndFiltersStore)
local createThumbnailLatencyStore = require(script.Parent.Parent.Stores.createThumbnailLatencyStore)

local function createAvatarEditorStores()
	local avatarEditorStores

	local function startNewSearches()
		local searchInventoryStores = avatarEditorStores.searchInventoryStores
		if not searchInventoryStores then
			return
		end
		for _, searchInventoryStore in searchInventoryStores do
			searchInventoryStore.startNewSearch()
		end
	end

	avatarEditorStores = {
		categoryInventoryStores = {},
		sortAndFiltersStore = createSortAndFiltersStore(),

		thumbnailLatencyStores = {},
		inventorySearchStore =
			if FFlagAXEnableInventorySearch then createInventorySearchStore(startNewSearches) else nil,

		searchInventoryStores = if FFlagAXEnableInventorySearch then {} else nil,
	}
	return avatarEditorStores
end

return createAvatarEditorStores