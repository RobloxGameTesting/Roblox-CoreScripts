local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)

local FFlagAXSduiCatalogItemGridHydrateOverlappingPages = require(parent.AvatarExperienceFlags).FFlagAXSduiCatalogItemGridHydrateOverlappingPages
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking
local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore
local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)
local selectHydratedWidgetData = require(AvatarExperienceCatalog.State.Selectors.selectHydratedWidgetData)
local getCatalogContentToHydrate = require(AvatarExperienceCatalog.Utils.getCatalogContentToHydrate)
local useCatalogPageMonolithDependencies = require(AvatarExperienceCatalog.Providers.useCatalogPageMonolithDependencies)

local v = {}

local count = 0

local function useHydrateCatalogItemGridOnDemandEffect(current: string?, p)
	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local fetchHydratedWidgetContent = catalogPageMonolithDependencies.fetchHydratedWidgetContent

	local networking = useNetworking()
	local store = useStore()

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local ref3 = if FFlagAXSduiCatalogItemGridHydrateOverlappingPages then React.useRef({}) else nil

	React.useEffect(
		function()
			if not current or current == "" then
				return
			end

			local current2 = p or v
			if ref.current == current and ref2.current == current2 then
				return
			end

			local hydratedWidgetData = selectHydratedWidgetData(store:getState())

			local catalogContentToHydrate = getCatalogContentToHydrate(current2, hydratedWidgetData, nil)

			ref.current = current
			ref2.current = current2

			if FFlagAXSduiCatalogItemGridHydrateOverlappingPages then
				local refCurrent = ref3.current
				local list = {}
				local texts = {}
				for _, v2 in catalogContentToHydrate do
					local text = `{v2.type}:{v2.id}`
					if not refCurrent[text] then
						refCurrent[text] = true
						table.insert(list, v2)
						table.insert(texts, text)
					end
				end

				if #list == 0 then
					return
				end

				local function settle()
					for _, text in texts do
						refCurrent[text] = nil
					end
				end
				count += 1

				Promise.resolve(fetchHydratedWidgetContent(networking, list, `{current}:{count}`))
					:andThen(settle, settle)
			else
				if #catalogContentToHydrate == 0 then
					return
				end

				fetchHydratedWidgetContent(networking, catalogContentToHydrate, current)
			end
		end,
		{
			current,
			p,
			networking,
			fetchHydratedWidgetContent,
			store,
		}
	)
end

return useHydrateCatalogItemGridOnDemandEffect