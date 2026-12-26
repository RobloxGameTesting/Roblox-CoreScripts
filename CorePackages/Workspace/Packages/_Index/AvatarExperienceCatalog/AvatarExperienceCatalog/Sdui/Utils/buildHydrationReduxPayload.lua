local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceRodux = require(parent.AvatarExperienceRodux)
local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local function buildHydrationReduxPayload(a, b)
	local hydrationReduxPayload = {}

	for _, value in a do
		local kind = value.type
		local id = tostring(value.id)
		if not hydrationReduxPayload[kind] then
			hydrationReduxPayload[kind] = {}
		end
		local clone = table.clone(value)
		clone.id = id
		hydrationReduxPayload[kind][id] = clone
	end

	for _, v in b do
		local kind = v.type
		local id = tostring(v.id)
		if not hydrationReduxPayload[kind] then
			hydrationReduxPayload[kind] = {}
		end
		if not hydrationReduxPayload[kind][id] then
			hydrationReduxPayload[kind][id] = {
				id = id,
				type = kind,
				failedToHydrate = true,
			}
		end
	end

	return hydrationReduxPayload
end

return buildHydrationReduxPayload