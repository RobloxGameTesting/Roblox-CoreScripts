local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local t = require(parent.t)
local Signals = require(parent.Signals)

local FFlagAXSduiSeeAllResponsiveColumns = require(parent.SharedFlags).FFlagAXSduiSeeAllResponsiveColumns

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local marketplaceCatalogSortResponseItemValidator = t.interface({
	id = t.string,
	type = t.string,
	hydrationPriority = t.number,
	hydrationCount = t.number,
	content = t.table,
	previewColumns = t.optional(t.number),
	previewColumnsByScreenSize =
		if FFlagAXSduiSeeAllResponsiveColumns then t.optional(t.map(t.string, t.number)) else nil,

	title = t.optional(t.string),
	description = t.optional(t.string),
	cardStyle = t.optional(t.table),
	cardFooters = t.optional(t.table),
	tagId = t.optional(t.string),
})

return { marketplaceCatalogSortResponseItemValidator = marketplaceCatalogSortResponseItemValidator }