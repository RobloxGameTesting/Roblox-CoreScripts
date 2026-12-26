local AvatarEditorCategories = require(script.Enums.AvatarEditorCategories)
local AvatarEditorSubcategories = require(script.Enums.AvatarEditorSubcategories)
local CatalogCategories = require(script.Enums.CatalogCategories)
local CatalogCategoryTaxonomyUUIDs = require(script.Enums.CatalogCategoryTaxonomyUUIDs)
local Constants = require(script.Constants)
local FocusType = require(script.Enums.FocusType)
local HeadShape = require(script.Enums.HeadShape)
local InventoryOutfitType = require(script.Enums.InventoryOutfitType)
local ItemTypeEnum = require(script.Enums.ItemTypeEnum)
local ItemLicenseType = require(script.Enums.ItemLicenseType)
local RecommendationsType = require(script.Enums.RecommendationsType)
local AnalyticsMetadataType = require(script.Types.AnalyticsMetadataType)
local CommonTypes = require(script.Types.CommonTypes)
local DiscountType = require(script.Types.DiscountType)
local TimedOptionType = require(script.Types.TimedOptionType)
local IncludedItem = require(script.Types.IncludedItem)
local ItemExperienceData = require(script.Types.ItemExperienceData)
local AXItemInfo = require(script.Types.AXItemInfo)
local AXCollectibleItemInfo = require(script.Types.AXCollectibleItemInfo)
local AXCollectibleInstance = require(script.Types.AXCollectibleInstance)
local WidgetContentTypes = require(script.Types.WidgetContentTypes)
local createAvatarSettingsStore = require(script.Stores.AvatarSettingsStore.createAvatarSettingsStore)

return {
	["jest.config"] = script["jest.config"],
	Constants = Constants,
	Enums = {
		AvatarEditorCategories = AvatarEditorCategories,
		AvatarEditorSubcategories = AvatarEditorSubcategories,
		CatalogCategories = CatalogCategories,
		CatalogCategoryTaxonomyUUIDs = CatalogCategoryTaxonomyUUIDs,
		FocusType = FocusType,
		HeadShape = HeadShape,
		InventoryOutfitType = InventoryOutfitType,
		ItemTypeEnum = ItemTypeEnum,
		ItemLicenseType = ItemLicenseType,
		RecommendationsType = RecommendationsType,
	},
	Stores = {
		getAvatarSettingsStore = require(script.Stores.AvatarSettingsStore.getAvatarSettingsStore),
		getLayeredClothingEntryPageStore = require(
			script.Stores.LayeredClothingEntryPageStore.getLayeredClothingEntryPageStore
		),
		getLayeredClothingLastSavedSortStore = require(
			script.Stores.LayeredClothingLastSavedSortStore.getLayeredClothingLastSavedSortStore
		),
	},
}