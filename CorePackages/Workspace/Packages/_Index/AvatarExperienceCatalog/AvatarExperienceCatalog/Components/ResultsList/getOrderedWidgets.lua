local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local function getOrderedWidgets(widgets)
	local positions = {}
	for k in widgets do
		local position = tonumber(k)
		if position then
			table.insert(positions, position)
		end
	end
	table.sort(positions)

	local orderedWidgets = {}
	for _, position in positions do
		local widget = widgets[tostring(position)]
		if widget.content and #widget.content > 0 then
			table.insert(orderedWidgets, { position = position, widget = widget })
		end
	end
	return orderedWidgets
end

return getOrderedWidgets