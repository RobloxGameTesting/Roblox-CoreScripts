local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RecycledFeedTypes = require(parent.AvatarExperienceUIKit.RecycledFeedTypes)

local CatalogViewRecyclerRows = require(script.Parent.CatalogViewRecyclerRows)

local RowKind = CatalogViewRecyclerRows.RowKind

local function RowContent(p)
	return p.payload.renderInfo.render({ index = p.payload.index })
end

local function CatalogViewRecyclerContentRow(props)
	return React.createElement(RowContent, {
		key = props.itemKey .. "|" .. props.payload.renderInfo.key,
		payload = props.payload,
	})
end

local function CatalogViewRecyclerChromeRow(p)
	return p.payload
end

return {
	rowViews = {
		[RowKind.Row] = CatalogViewRecyclerContentRow,
		[RowKind.ListHeader] = CatalogViewRecyclerChromeRow,
		[RowKind.ListFooter] = CatalogViewRecyclerChromeRow,
	},
}