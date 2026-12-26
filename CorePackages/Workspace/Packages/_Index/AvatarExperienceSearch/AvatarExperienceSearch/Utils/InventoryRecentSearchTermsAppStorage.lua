local createRecentSearchTermsStorage = require(script.Parent.createRecentSearchTermsStorage)

local axInventoryRecentSearchesStorageKey = game:GetEngineFeature("AXInventoryRecentSearchesStorageKey")

local useMemoryStorage = game:DefineFastFlag("AXInventoryRecentSearchesUseMemStorageDev", false)

return createRecentSearchTermsStorage("AXInventoryRecentSearches", {
	useMemoryStorage = useMemoryStorage or not axInventoryRecentSearchesStorageKey,
})