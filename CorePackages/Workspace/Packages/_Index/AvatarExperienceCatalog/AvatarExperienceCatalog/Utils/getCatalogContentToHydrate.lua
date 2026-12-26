local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMigrateAllTabToSduiDev = AvatarExperienceFlags.FFlagAXMigrateAllTabToSduiDev

local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local function getCatalogContentToHydrate(list, byType, p: number?)
	local catalogContentToHydrate = {}
	if not list or #list == 0 then
		return catalogContentToHydrate
	end

	local count = if p ~= nil then math.min(p, #list) else #list

	local byType2 = {}

	for i = 1, count do
		local item = list[i]
		local kind = item.type

		local v = byType2[kind]
		if v == nil then
			v = if byType and byType[kind] then byType[kind] else false

			byType2[kind] = v
		end

		local v2 = if v then v[item.id] else nil

		if kind == ItemTypeEnum.Look and not FFlagAXMigrateAllTabToSduiDev or not v2 then
			table.insert(catalogContentToHydrate, item)
		end
	end

	return catalogContentToHydrate
end

return getCatalogContentToHydrate