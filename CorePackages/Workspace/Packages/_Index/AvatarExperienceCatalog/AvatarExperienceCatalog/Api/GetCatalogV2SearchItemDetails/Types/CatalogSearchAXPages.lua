local AXPagesTypes = require(script.Parent.AXPagesTypes)
local AXPagesImpl = require(script.Parent.AXPagesImpl)

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local getCatalogV2SearchItemDetails = require(script.Parent.Parent.getCatalogV2SearchItemDetails)
local getCatalogV2SearchItemDetails2 = getCatalogV2SearchItemDetails.getCatalogV2SearchItemDetails

local CatalogV2SearchItemDetails = require(AvatarExperienceCatalog.Models.CatalogV2SearchItemDetails)

local function fetchNextPage(callback, p, cursor: string)
	if cursor and cursor ~= "" then
		p.cursor = cursor
	end

	local catalogV2SearchItemDetails = getCatalogV2SearchItemDetails2(callback, p)
	local result = catalogV2SearchItemDetails:expect()

	return {
		data = result and result.data or {},
		nextPageCursor = result and result.nextPageCursor or nil,
	}
end

local CatalogSearchAXPages = {}

function CatalogSearchAXPages.new(callback, p, p2, p3: string?)
	local function fetchNextPageWithContext(cursor: string)
		return fetchNextPage(callback, p, cursor)
	end

	return AXPagesImpl.new(p2, p3, fetchNextPageWithContext)
end

return CatalogSearchAXPages