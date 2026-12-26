local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local DataHydration = require(parent.DataHydration)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXM41AllCategoriesToTaxonomy = AvatarExperienceFlags.FFlagAXM41AllCategoriesToTaxonomy
local FFlagAXSduiCatalogSearchShowWidgets = AvatarExperienceFlags.FFlagAXSduiCatalogSearchShowWidgets
local FFlagAXSduiCatalogTaxonomyFromServer = AvatarExperienceFlags.FFlagAXSduiCatalogTaxonomyFromServer

local HttpService = game:GetService("HttpService")

local pageTypes = {
	AllAnimations = "AllAnimation",
	AnimationBundles = "Animation",
	Emotes = "Emotes",
}

local byId = {
	Recommended = {
		Name = "All",
		CategoryFilter = "Recommended",
		ShowWidgets = if FFlagAXSduiCatalogSearchShowWidgets then true else nil,
		ShowSponsored = if FFlagAXSduiCatalogSearchShowWidgets then true else nil,
		ShowTopics = if FFlagAXSduiCatalogSearchShowWidgets then true else nil,
	},

	HighDefinition = { CategoryFilter = "HighDefinition" },
}

local function widgetContextFromName(name: string): string -- 1 equivalent call inferred from this helper
	local text = name:gsub(" ", "-"):gsub("%.", "-")
	return `catalog-tab:{string.lower(text)}`
end

local function createMapMarketplaceCategoryToCatalogCategory()
	local guidsById = {}

	local function getOrCreateSearchUuid(id: string) -- 1 equivalent call inferred from this helper
		local guid = guidsById[id]
		if guid then
			return guid
		end
		local httpServiceGuid = HttpService:GenerateGUID(true)
		guidsById[id] = httpServiceGuid
		return httpServiceGuid
	end

	local function mapInternal(data, bySubcategory, flag: boolean?, dict)
		dict[data.id] = true

		local subcategories
		if data.subcategories and #data.subcategories > 0 then
			subcategories = {}
			for _, subcategory in data.subcategories do
				if dict[subcategory] then
					continue
				end
				local data2 = bySubcategory[subcategory]
				if data2 then
					table.insert(
						subcategories,
						mapInternal(data2, bySubcategory, true, dict)
					)
				end
			end

			if #subcategories == 0 then
				subcategories = nil
			end
		end

		dict[data.id] = nil

		local entry = byId[data.id]
		return {
			Id = data.id,
			Name = if entry and entry.Name then entry.Name else data.name,
			CategoryFilter = if entry then entry.CategoryFilter else nil,
			ShowWidgets = if FFlagAXSduiCatalogSearchShowWidgets and entry then entry.ShowWidgets else nil,
			ShowSponsored = if FFlagAXSduiCatalogSearchShowWidgets and entry then entry.ShowSponsored else nil,
			ShowTopics = if FFlagAXSduiCatalogSearchShowWidgets and entry then entry.ShowTopics else nil,
			Title = data.title,
			LocalizedTitle = data.title,
			WidgetContext = widgetContextFromName(data.name), -- inferred equivalent call
			SearchUuid = getOrCreateSearchUuid(data.id), -- inferred equivalent call

			TaxonomyUuid = if (FFlagAXSduiCatalogTaxonomyFromServer or FFlagAXM41AllCategoriesToTaxonomy) and data.taxonomyId ~= nil and data.taxonomyId ~= ""
				then data.taxonomyId
				else nil,

			AssetTypeIdStrings = data.assetTypes,
			BundleTypes = data.bundleTypes,
			TileType = data.tileType,
			TimeToRefresh = data.timeToRefresh,
			CategoryId = data.categoryId,
			SubcategoryId = data.subcategoryId,
			CameraFocus = data.cameraFocus,
			CameraZoomRadius = data.cameraZoomRadius,
			CanAnimateCameraBasedMood = data.canAnimateCameraBasedMood,

			LooksWidgetContextForOrganicContent = if data.looksWidgetContextForOrganicContent ~= nil and data.looksWidgetContextForOrganicContent ~= ""
				then data.looksWidgetContextForOrganicContent
				else nil,

			PageType = pageTypes[data.name],
			Subcategories = subcategories,
			isSubcategory = if flag then true else nil,
		}
	end

	local function map(data, p, flag: boolean?)
		return mapInternal(data, p, flag, {})
	end

	local function clear()
		table.clear(guidsById)
	end

	return {
		map = map,
		clear = clear,
	}
end

return createMapMarketplaceCategoryToCatalogCategory