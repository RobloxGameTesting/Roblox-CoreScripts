local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMigrateAllTabToSduiDev = AvatarExperienceFlags.FFlagAXMigrateAllTabToSduiDev

local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local WidgetConstants = require(AvatarExperienceCatalog.WidgetConstants)
local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)

local selectHydratedWidgetData = require(AvatarExperienceCatalog.State.Selectors.selectHydratedWidgetData)

local useCatalogPageMonolithDependencies = require(AvatarExperienceCatalog.Providers.useCatalogPageMonolithDependencies)

local defineFastInt = game:DefineFastInt("AXCarouselMaxItems", 50)

local function getContentToHydrate(p, hydratedWidgetData, p2: number?)
	local contentToHydrate = {}
	local content = p and p.content
	if not content or #content == 0 then
		return contentToHydrate
	end

	local count = math.min(p2 or defineFastInt, #content)

	local byType = {}

	for i = 1, count do
		local entry = content[i]
		local kind = entry.type

		local v = byType[kind]
		if v == nil then
			v = hydratedWidgetData and hydratedWidgetData[kind] or false
			byType[kind] = v
		end

		local v2 = v and v[entry.id]

		if kind == ItemTypeEnum.Look and not FFlagAXMigrateAllTabToSduiDev or not v2 then
			table.insert(contentToHydrate, entry)
		end
	end

	return contentToHydrate
end

local function useHydrateCatalogSortOnDemandEffect(p, p2, p3: number)
	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local fetchHydratedWidgetContent = catalogPageMonolithDependencies.fetchHydratedWidgetContent

	local networking = useNetworking()
	local store = useStore()

	local ref = React.useRef(nil)

	React.useEffect(
		function()
			local id = p and p.id
			if not id or p.type == WidgetConstants.Types.MySharedAvatarsWidget then
				return
			end

			if ref.current == id then
				return
			end

			local v

			if p2 and p2.customizedDataMap and p2.customizedDataMap.hydrateOnlyVisibleItems then
				v = p3
			end

			local hydratedWidgetData = selectHydratedWidgetData(store:getState())

			local contentToHydrate = getContentToHydrate(p, hydratedWidgetData, v)
			if #contentToHydrate == 0 then
				return
			end

			ref.current = id
			fetchHydratedWidgetContent(networking, contentToHydrate, id)
		end,
		{
			p,
			p2,
			p3,
			networking,
			fetchHydratedWidgetContent,
			store,
		}
	)
end

return useHydrateCatalogSortOnDemandEffect