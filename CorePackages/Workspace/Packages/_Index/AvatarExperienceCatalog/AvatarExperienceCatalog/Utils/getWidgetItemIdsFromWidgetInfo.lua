local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local function getWidgetItemIdsFromWidgetInfo(p, p2: number)
	local widgetItemIds = {}
	if not p or not p.content then
		return widgetItemIds
	end
	local content = p.content
	local count = math.min(#content, p2)
	for i = 1, count do
		local entry = content[i]
		if entry ~= nil and entry.id ~= nil then
			table.insert(widgetItemIds, tostring(entry.id))
		end
	end
	return widgetItemIds
end

return getWidgetItemIdsFromWidgetInfo