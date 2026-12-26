local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local typeSet = {
	Asset = true,
	Bundle = true,
	Look = true,
}

local function collectDedupedHydrationContent(list, list2, byType, p: number?)
	local count = if p then math.min(p, #list) else #list
	for i = 1, count do
		local item = list[i]
		local kind = tostring(item.type)
		local id = tostring(item.id)
		if not typeSet[kind] then
			continue
		end
		local v = byType[kind] or {}
		if v[id] then
			continue
		end
		v[id] = true
		byType[kind] = v

		table.insert(list2, item)
	end
end

return collectDedupedHydrationContent