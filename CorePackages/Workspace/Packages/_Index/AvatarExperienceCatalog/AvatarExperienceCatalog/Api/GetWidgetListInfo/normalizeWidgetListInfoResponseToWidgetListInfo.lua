local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local normalize = AvatarExperienceCommon.Utils.normalize
local normalizeBoolean = normalize.normalizeBoolean
local normalizeString = normalize.normalizeString
local normalizeNotEmptyString = normalize.normalizeNotEmptyString
local normalizeNumber = normalize.normalizeNumber
local normalizeStringToBoolean = normalize.normalizeStringToBoolean
local makeNormalizeTableFn = normalize.makeNormalizeTableFn
local makeNormalizeListFn = normalize.makeNormalizeListFn
local makeNormalizeUnionFn = normalize.makeNormalizeUnionFn
local makeNormalizeValueFn = normalize.makeNormalizeValueFn
local makeRequired = normalize.makeRequired

local FFlagAXHeroUnitActionButton = AvatarExperienceFlags.FFlagAXHeroUnitActionButton

local WidgetListInfo = require(AvatarExperienceCatalog.Models.WidgetListInfo)

local function makeNormalizeResponsiveValueFn(p) -- 3 equivalent calls inferred from this helper
	return makeNormalizeTableFn({
		default = p,
		xSmall = p,
		small = p,
		medium = p,
		large = p,
		xLarge = p,
		x2Large = p,
		landscape = p,
		portrait = p,
	})
end

local function makeNormalizedThemeValueFn(normalizeListFn) -- 1 equivalent call inferred from this helper
	return makeNormalizeTableFn({
		default = normalizeListFn,
		light = normalizeListFn,
		dark = normalizeListFn,
	})
end

local normalizeResponsiveValueFn = makeNormalizeResponsiveValueFn(normalizeNumber) -- inferred equivalent call

local normalizeTableFn = makeNormalizeTableFn({
	r = makeRequired(normalizeNumber),
	g = makeRequired(normalizeNumber),
	b = makeRequired(normalizeNumber),
})

local normalizeTableFn2 = makeNormalizeTableFn({
	x = makeRequired(normalizeNumber),
	y = makeRequired(normalizeNumber),
})
local normalizeResponsiveValueFn2 = makeNormalizeResponsiveValueFn(normalizeTableFn2) -- inferred equivalent call
local normalizeTableFn3 = makeNormalizeTableFn({
	type = makeRequired(makeNormalizeValueFn({ "ImageBackground" })),
	color = normalizeTableFn,
	resourceIdentifier = makeNormalizeResponsiveValueFn(normalizeString), -- inferred equivalent call
	anchorPoint = normalizeResponsiveValueFn2,
	position = normalizeResponsiveValueFn2,
	transparency = normalizeResponsiveValueFn,
})

local normalizeTableFn4 = makeNormalizeTableFn({
	time = makeRequired(normalizeNumber),
	color = makeRequired(normalizeTableFn),
})

local normalizeTableFn5 = makeNormalizeTableFn({
	time = makeRequired(normalizeNumber),
	number = makeRequired(normalizeNumber),
})

local normalizeTableFn6 = makeNormalizeTableFn({
	type = makeRequired(makeNormalizeValueFn({ "GradientBackground" })),
	colorSequence = makeRequired(makeNormalizeListFn(normalizeTableFn4)),
	rotation = normalizeNumber,
	transparency = makeNormalizeUnionFn({ normalizeNumber, makeNormalizeListFn(normalizeTableFn5) }),
	offset = normalizeTableFn2,
})

local normalizeUnionFn = makeNormalizeUnionFn({ normalizeTableFn3, normalizeTableFn6 })

local normalizedThemeValueFn = makeNormalizedThemeValueFn(makeNormalizeListFn(normalizeUnionFn)) -- inferred equivalent call

local normalizeTableFn7 = makeNormalizeTableFn({ backgroundLayers = normalizedThemeValueFn })

local normalizeUnionFn2 = makeNormalizeUnionFn({
	makeNormalizeValueFn({ "Wide", "Tall", "Square" }),
	function(p): number?
		if p then
			return tonumber(p)
		end
		return nil
	end,
})

local normalizeTableFn8 = makeNormalizeTableFn({
	backgroundLayers = normalizedThemeValueFn,
	thumbnailAspectRatio = normalizeUnionFn2,
})

local normalizeTableFn9 = makeNormalizeTableFn({
	contentType = makeNormalizeValueFn({ "ItemName", "AgentName", "Price", "PriceRange" }),
})

local normalizeListFn = makeNormalizeListFn(normalizeTableFn9)

local normalizeTableFn10 = makeNormalizeTableFn({
	continueBrowsingTitle = normalizeString,
	shouldUseDefaultTemplatesAcrossTabs = normalizeString,
	creatorNameTileFooterEnabled = normalizeString,
	hydrateOnlyVisibleItems = normalizeStringToBoolean,
	disableOrganicContentFetch = normalizeStringToBoolean,
})

local normalizeTableFn11 = makeNormalizeTableFn({
	type = makeRequired(makeNormalizeValueFn({ "Carousel" })),
	numItemsToShow = normalizeNumber,
	seeAllButton = normalizeBoolean,
	title = normalizeString,
	localizedTitle = normalizeString,
	description = normalizeString,
	localizedDescription = normalizeString,
	widgetStyle = normalizeTableFn7,
	cardStyle = normalizeTableFn8,
	itemFooters = normalizeListFn,
	previewRows = normalizeResponsiveValueFn,
	previewColumns = normalizeResponsiveValueFn,
})

local normalizeTableFn12 = makeNormalizeTableFn({
	type = makeRequired(makeNormalizeValueFn({ "ItemGroup" })),
	seeAllButton = normalizeBoolean,
	title = normalizeString,
	localizedTitle = normalizeString,
	description = normalizeString,
	localizedDescription = normalizeString,
	widgetStyle = normalizeTableFn7,
	cardStyle = normalizeTableFn8,
	itemFooters = normalizeListFn,
	previewRows = normalizeResponsiveValueFn,
	previewColumns = normalizeResponsiveValueFn,
})

local normalizeTableFn13
if FFlagAXHeroUnitActionButton then
	normalizeTableFn13 = makeNormalizeTableFn({
		action = makeRequired(makeNormalizeValueFn({ "OpenRobloxPlus", "OpenFreeRobloxPlus" })),
		localizedText = { fn = normalizeNotEmptyString },
	})
end

local normalizeTableFn14 = makeNormalizeTableFn({
	type = makeRequired(makeNormalizeValueFn({ "HeroUnit" })),
	numItemsToShow = normalizeNumber,
	seeAllButton = normalizeBoolean,
	title = normalizeString,
	localizedTitle = normalizeString,
	description = normalizeString,
	localizedDescription = normalizeString,
	widgetStyle = normalizeTableFn7,
	cardStyle = normalizeTableFn8,
	itemFooters = normalizeListFn,
	previewRows = normalizeResponsiveValueFn,
	previewColumns = normalizeResponsiveValueFn,
	availableUntil = normalizeString,
	button = normalizeTableFn13,
})

local normalizeTableFn15 = makeNormalizeTableFn({
	customizedDataMap = normalizeTableFn10,
	defaultItemCarouselTemplate = normalizeTableFn11,
	defaultItemGroupTemplate = normalizeTableFn12,
	defaultTemplate = normalizeTableFn12,
})

local normalizeTableFn16 = makeNormalizeTableFn({
	id = makeRequired(normalizeNumber),
	type = makeRequired(makeNormalizeValueFn({ "Bundle" })),
})

local normalizeTableFn17 = makeNormalizeTableFn({
	id = makeRequired(normalizeNumber),
	type = makeRequired(makeNormalizeValueFn({ "Asset" })),
})

local normalizeTableFn18 = makeNormalizeTableFn({
	id = makeRequired(normalizeString),
	type = makeRequired(makeNormalizeValueFn({ "Look" })),
	displayProperties = makeNormalizeTableFn({ animatedAvatarEmoteAssetIds = normalizeString }),
})

local normalizeListFn2 = makeNormalizeListFn(makeNormalizeUnionFn({
	normalizeTableFn16,
	normalizeTableFn17,
	normalizeTableFn18,
}))

local normalizeTableFn19 = makeNormalizeTableFn({
	id = makeRequired(normalizeString),
	type = makeRequired(normalizeString),
	content = makeRequired(normalizeListFn2),
	template = makeRequired(makeNormalizeUnionFn({
		normalizeTableFn12,
		normalizeTableFn11,
		normalizeTableFn14,
	})),
	tagId = normalizeString,
})

local function normalizeWidgets(items)
	if typeof(items) ~= "table" then
		return nil, nil
	end
	local tableFns = {}
	local list = {}
	for k, item in items do
		local tableFn, v = normalizeTableFn19(item)
		table.insert(list, v)

		local text = tostring(tonumber(k) + 1)
		tableFns[text] = tableFn
	end
	local text
	if next(list) then
		text = table.concat(list, " ")
	end
	return tableFns, text
end

local normalizeTableFn20 = makeNormalizeTableFn({
	configuration = normalizeTableFn15,
	widgets = normalizeWidgets,
})

return normalizeTableFn20