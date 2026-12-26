local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local AvatarExperienceRodux = require(parent.AvatarExperienceRodux)
local Logging = require(parent.AppCommonLib).Logging

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSduiSeeAllPageRequestId = AvatarExperienceFlags.FFlagAXSduiSeeAllPageRequestId

local buildFocusedSortWidgetInfo = require(script.Parent.buildFocusedSortWidgetInfo)
local hydrateCatalogSortById = require(script.Parent.hydrateCatalogSortById)

local function buildAlreadyHydratedSet(hydratedWidgetData)
	if not hydratedWidgetData then
		return nil
	end
	local sets = {}
	for k, item in hydratedWidgetData do
		if typeof(item) ~= "table" then
			continue
		end
		local sets2 = {}
		for k2, value in item do
			if typeof(value) == "table" and value.failedToHydrate ~= true then
				sets2[tostring(k2)] = true
			end
		end
		if next(sets2) ~= nil then
			sets[tostring(k)] = sets2
		end
	end
	if next(sets) == nil then
		return nil
	end
	return sets
end

local function useApplySduiFocusedSort(data)
	local dispatch = useDispatch()
	return React.useCallback(
		function(data2, kind: string?, p): boolean
			if not kind or kind == "" then
				Logging.warn(
					"useApplySduiFocusedSort: missing context for sortId=" .. tostring(data2 and data2.sortId)
						.. "; SDUI catalog isn't propagating context to ResultsList. "
						.. "Verify FFlagAXMigrateAllTabToSduiDev is on."
				)
				return false
			end

			local v = {
				title = data2.title,
				description = data2.description,
				tooltipText = data2.tooltipText,
			}
			local focusedSortWidgetInfo

			if FFlagAXSduiSeeAllPageRequestId then
				local pageRequestId = if data.getPageRequestId then data.getPageRequestId() else nil
				focusedSortWidgetInfo = buildFocusedSortWidgetInfo(data2.sortId, kind, v, pageRequestId)
			else
				focusedSortWidgetInfo = buildFocusedSortWidgetInfo(data2.sortId, kind, v)
			end
			if not focusedSortWidgetInfo then
				Logging.warn(
					"useApplySduiFocusedSort: synthesizer returned nil for sortId=" .. tostring(data2.sortId)
						.. " context=" .. tostring(kind)
				)
				return false
			end
			dispatch(data.SetWidgetInfo(focusedSortWidgetInfo.widgetInfo, focusedSortWidgetInfo.requestId, nil, kind))

			local alreadyHydratedSet
			if data.getHydratedWidgetData then
				alreadyHydratedSet = buildAlreadyHydratedSet(data.getHydratedWidgetData())
			end

			hydrateCatalogSortById(
				dispatch,
				p,
				data.SetHydratedWidgetData,
				data.CatalogWebApi,
				data2.sortId,
				alreadyHydratedSet
			)
			return true
		end,
		{
			dispatch,
			data.SetWidgetInfo,
			data.SetHydratedWidgetData,
			data.CatalogWebApi,
			data.getHydratedWidgetData,
			if FFlagAXSduiSeeAllPageRequestId then data.getPageRequestId else nil,
		}
	)
end

return useApplySduiFocusedSort