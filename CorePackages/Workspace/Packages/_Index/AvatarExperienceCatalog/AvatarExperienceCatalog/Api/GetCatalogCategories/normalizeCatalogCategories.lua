local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local normalize = AvatarExperienceCommon.Utils.normalize
local normalizeBoolean = normalize.normalizeBoolean
local normalizeString = normalize.normalizeString
local normalizeNumber = normalize.normalizeNumber
local makeNormalizeTableFn = normalize.makeNormalizeTableFn
local normalizeNotEmptyString = normalize.normalizeNotEmptyString

local HttpService = game:GetService("HttpService")

local CatalogCategories = require(AvatarExperienceCatalog.Models.CatalogCategories)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogCategoriesSDUI = AvatarExperienceFlags.FFlagAXCatalogCategoriesSDUI

local function SearchUuid(): string -- 1 equivalent call inferred from this helper
	return HttpService:GenerateGUID(true)
end

local function extractShowCatalogContentActionRequestParams(p)
	local requestParams
	if p.props and p.props.OnActivated then
		for _, v in p.props.OnActivated do
			if v.componentType == "ShowCatalogContentAction" then
				requestParams = v.props and v.props.requestParams
				break
			end
		end
	end
	return requestParams
end

local function extractWidgetContext(p)
	local context
	if p.props and p.props.OnActivated then
		for _, v in p.props.OnActivated do
			if v.componentType == "ShowWidgetContentAction" then
				context = v.props and v.props.requestParams and v.props.requestParams.context
				break
			end
		end
	end
	return context
end

local function stringToBoolean(value) -- 2 equivalent calls inferred from this helper
	if type(value) == "boolean" then
		return value, nil
	end

	if type(value) == "string" then
		if value == "True" then
			return true, nil
		elseif value == "False" then
			return false, nil
		end
		return nil, 'Invalid boolean string value, expected "True" or "False"'
	end

	return nil, "Expected boolean or string"
end

local function splitCommaSeparatedString(text: string?)
	if not text or text == "" then
		return nil
	end

	local parts = string.split(text, ",")
	local parts2 = {}
	for _, part in parts do
		if part ~= "" then
			table.insert(parts2, part)
		end
	end

	return #parts2 > 0 and parts2 or nil
end

local function normalizeAssetTypeIdStrings(p) -- 1 equivalent call inferred from this helper
	local showCatalogContentActionRequestParams = extractShowCatalogContentActionRequestParams(p)
	local assetTypeIds = showCatalogContentActionRequestParams and showCatalogContentActionRequestParams.assetTypeIds

	if assetTypeIds == nil or assetTypeIds == "" then
		return nil, nil
	end

	local str, v = normalizeString(assetTypeIds)
	if v then
		return nil, v
	end

	local splitCommaSeparatedString2 = splitCommaSeparatedString(str)
	return splitCommaSeparatedString2, nil
end

local function normalizeBundleTypes(p) -- 1 equivalent call inferred from this helper
	local showCatalogContentActionRequestParams = extractShowCatalogContentActionRequestParams(p)
	local bundleTypeIds = showCatalogContentActionRequestParams and showCatalogContentActionRequestParams.bundleTypeIds

	if bundleTypeIds == nil or bundleTypeIds == "" then
		return nil, nil
	end

	local str, v = normalizeString(bundleTypeIds)
	if v then
		return nil, v
	end

	local splitCommaSeparatedString2 = splitCommaSeparatedString(str)
	return splitCommaSeparatedString2, nil
end

local function normalizeTaxonomy(p) -- 1 equivalent call inferred from this helper
	local showCatalogContentActionRequestParams = extractShowCatalogContentActionRequestParams(p)
	local notEmptyString, v = normalizeNotEmptyString(
		showCatalogContentActionRequestParams and showCatalogContentActionRequestParams.taxonomyId
	)
	return notEmptyString, v
end

local function normalizeWidgetContext(p) -- 1 equivalent call inferred from this helper
	local widgetContext = extractWidgetContext(p)
	return widgetContext, nil
end

local function normalizeSearchUuid() -- 1 equivalent call inferred from this helper
	local uuid = SearchUuid() -- inferred equivalent call
	return uuid, nil
end

local function normalizePillTitle(p) -- 3 equivalent calls inferred from this helper
	local pillTitle = p.props and p.props.pillTitle
	local str, v

	if FFlagAXCatalogCategoriesSDUI then
		str, v = normalizeNotEmptyString(pillTitle)
	else
		str, v = normalizeString(pillTitle)
	end
	return str, v
end

local function normalizePillId(p) -- 1 equivalent call inferred from this helper
	local pillId = p.props and p.props.pillId
	local str, v

	if FFlagAXCatalogCategoriesSDUI then
		str, v = normalizeNotEmptyString(pillId)
	else
		str, v = normalizeString(pillId)
	end
	return str, v
end

local function normalizeTimeToRefresh(p) -- 1 equivalent call inferred from this helper
	local timeToRefresh = p.props and p.props.timeToRefresh
	if timeToRefresh == nil or timeToRefresh == "" then
		return nil, nil
	end

	if type(timeToRefresh) == "string" then
		timeToRefresh = tonumber(timeToRefresh)
	end

	if timeToRefresh == nil then
		return nil, nil
	end
	local number, v = normalizeNumber(timeToRefresh)
	return number, v
end

local function normalizeCameraFocus(p) -- 1 equivalent call inferred from this helper
	local notEmptyString, v = normalizeNotEmptyString(p.props and p.props.cameraFocus)
	return notEmptyString, v
end

local function normalizeCameraZoomRadius(p) -- 1 equivalent call inferred from this helper
	local cameraZoomRadius = p.props and p.props.cameraZoomRadius
	if cameraZoomRadius == nil or cameraZoomRadius == "" then
		return nil, nil
	end

	if type(cameraZoomRadius) == "string" then
		cameraZoomRadius = tonumber(cameraZoomRadius)
	end

	if cameraZoomRadius == nil then
		return nil, nil
	end
	local number, v = normalizeNumber(cameraZoomRadius)
	return number, v
end

local function normalizeCanAnimateCameraBasedMood(p) -- 1 equivalent call inferred from this helper
	local canAnimateCameraBasedMood = p.props and p.props.canAnimateCameraBasedMood
	if canAnimateCameraBasedMood == nil or canAnimateCameraBasedMood == "" then
		return nil, nil
	end
	local v, v2 = stringToBoolean(canAnimateCameraBasedMood) -- inferred equivalent call
	if v2 then
		return nil, v2
	end

	local boolean, v3 = normalizeBoolean(v)
	return boolean, v3
end

local function normalizeDisableFilters(p) -- 1 equivalent call inferred from this helper
	local disableFilters = p.props and p.props.disableFilters
	if disableFilters == nil or disableFilters == "" then
		return nil, nil
	end
	local v, v2 = stringToBoolean(disableFilters) -- inferred equivalent call
	if v2 then
		return nil, v2
	end

	local boolean, v3 = normalizeBoolean(v)
	return boolean, v3
end

local function normalizePageType(p) -- 1 equivalent call inferred from this helper
	local notEmptyString, v = normalizeNotEmptyString(p.props and p.props.pageType)
	return notEmptyString, v
end

local function normalizeLooksWidgetContextForOrganicContent(p) -- 1 equivalent call inferred from this helper
	local showCatalogContentActionRequestParams = extractShowCatalogContentActionRequestParams(p)
	local context = showCatalogContentActionRequestParams and showCatalogContentActionRequestParams.context

	if context == nil or context == "" then
		return nil, nil
	end

	local str, v = normalizeString(context)
	return str, v
end

local function normalizeTooltipKey(p) -- 1 equivalent call inferred from this helper
	local notEmptyString, v = normalizeNotEmptyString(p.props and p.props.tooltipKey)
	return notEmptyString, v
end

local function normalizeTooltipBody(p) -- 1 equivalent call inferred from this helper
	local notEmptyString, v = normalizeNotEmptyString(p.props and p.props.tooltipBody)
	return notEmptyString, v
end

local function normalizeTileType(p) -- 1 equivalent call inferred from this helper
	local notEmptyString, v = normalizeNotEmptyString(p.props and p.props.tileType)
	return notEmptyString, v
end

local fn

local function fn2(p)
	if not p.props or not p.props.Configs or type(p.props.Configs) ~= "table" then
		return nil, nil
	end

	local result = {}
	local list = {}
	for _, config in p.props.Configs do
		local v, v2 = fn(config)
		if v2 then
			table.insert(list, v2)
		end
		if v and not v2 then
			table.insert(result, v)
		end
	end

	local text
	if next(list) then
		text = table.concat(list, " ")
	end

	return result, text
end

local function normalizeCategoryOrSubcategory(p, p2)
	if type(p) ~= "table" then
		return nil, "Config must be a table"
	end

	local texts = {}
	local pillId, v = normalizePillId(p) -- inferred equivalent call
	if v then
		table.insert(texts, "Id: " .. v)
	end
	local pillTitle, v2 = normalizePillTitle(p) -- inferred equivalent call
	if v2 then
		table.insert(texts, "Name: " .. v2)
	end
	local pillTitle2, v3 = normalizePillTitle(p) -- inferred equivalent call
	if v3 then
		table.insert(texts, "LocalizedTitle: " .. v3)
	end
	local pillTitle3, v4 = normalizePillTitle(p) -- inferred equivalent call
	if v4 then
		table.insert(texts, "Title: " .. v4)
	end
	local searchUuid, v5 = normalizeSearchUuid() -- inferred equivalent call
	if v5 then
		table.insert(texts, "SearchUuid: " .. v5)
	end
	local assetTypeIdStrings, v6 = normalizeAssetTypeIdStrings(p) -- inferred equivalent call
	if v6 then
		table.insert(texts, "AssetTypeIdStrings: " .. v6)
	end
	local bundleTypes, v7 = normalizeBundleTypes(p) -- inferred equivalent call
	if v7 then
		table.insert(texts, "BundleTypes: " .. v7)
	end

	local taxonomy
	if FFlagAXCatalogCategoriesSDUI then
		local v8
		taxonomy, v8 = normalizeTaxonomy(p) -- inferred equivalent call
		if v8 then
			table.insert(texts, "Taxonomy: " .. v8)
		end
	end
	local widgetContext, v8 = normalizeWidgetContext(p) -- inferred equivalent call
	if v8 then
		table.insert(texts, "WidgetContext: " .. v8)
	end
	local timeToRefresh, v9 = normalizeTimeToRefresh(p) -- inferred equivalent call
	if v9 then
		table.insert(texts, "TimeToRefresh: " .. v9)
	end
	local cameraFocus, v10 = normalizeCameraFocus(p) -- inferred equivalent call
	if v10 then
		table.insert(texts, "CameraFocus: " .. v10)
	end
	local cameraZoomRadius, v11 = normalizeCameraZoomRadius(p) -- inferred equivalent call
	if v11 then
		table.insert(texts, "CameraZoomRadius: " .. v11)
	end

	local subcategories
	if not p2.isSubcategory then
		local text
		subcategories, text = fn2(p)
		if text then
			table.insert(texts, "Subcategories: " .. text)
		end
	end
	local canAnimateCameraBasedMood, v12 = normalizeCanAnimateCameraBasedMood(p) -- inferred equivalent call
	if v12 then
		table.insert(texts, "CanAnimateCameraBasedMood: " .. v12)
	end
	local disableFilters, v13 = normalizeDisableFilters(p) -- inferred equivalent call
	if v13 then
		table.insert(texts, "DisableFilters: " .. v13)
	end
	local pageType, v14 = normalizePageType(p) -- inferred equivalent call
	if v14 then
		table.insert(texts, "PageType: " .. v14)
	end
	local looksWidgetContextForOrganicContent, v15 = normalizeLooksWidgetContextForOrganicContent(p) -- inferred equivalent call
	if v15 then
		table.insert(texts, "LooksWidgetContextForOrganicContent: " .. v15)
	end
	local tooltipKey, v16 = normalizeTooltipKey(p) -- inferred equivalent call
	if v16 then
		table.insert(texts, "TooltipKey: " .. v16)
	end
	local tooltipBody, v17 = normalizeTooltipBody(p) -- inferred equivalent call
	if v17 then
		table.insert(texts, "TooltipBody: " .. v17)
	end
	local tileType, v18 = normalizeTileType(p) -- inferred equivalent call
	if v18 then
		table.insert(texts, "TileType: " .. v18)
	end

	if #texts > 0 then
		local text = p2.isSubcategory and "Subcategory" or "Category"
		return nil, text .. " normalization failed: " .. table.concat(texts, "; ")
	end

	local state = {
		Id = pillId,
		Name = pillTitle,
		LocalizedTitle = pillTitle2,
		Title = pillTitle3,
		SearchUuid = searchUuid,
		AssetTypeIdStrings = assetTypeIdStrings,
		BundleTypes = bundleTypes,
		TaxonomyUuid = if FFlagAXCatalogCategoriesSDUI then taxonomy else nil,
		WidgetContext = widgetContext,
		TimeToRefresh = timeToRefresh,
		CameraFocus = cameraFocus,
		CameraZoomRadius = cameraZoomRadius,
		CanAnimateCameraBasedMood = canAnimateCameraBasedMood,
		DisableFilters = disableFilters,
		PageType = pageType,
		LooksWidgetContextForOrganicContent = looksWidgetContextForOrganicContent,
		TooltipKey = tooltipKey,
		TooltipBody = tooltipBody,
		TileType = tileType,
	}

	if p2.isSubcategory then
		state.isSubcategory = true
	elseif subcategories and #subcategories > 0 then
		state.Subcategories = subcategories
	end

	return state, nil
end

fn = function(config)
	return normalizeCategoryOrSubcategory(config, { isSubcategory = true })
end

local function fn3(item)
	return normalizeCategoryOrSubcategory(item, { isSubcategory = false })
end

local function normalizeConfigs(items)
	if type(items) ~= "table" then
		return {}, "Configs field must be a table"
	end

	local result = {}
	local list = {}
	for _, item in items do
		local v, v2 = fn3(item)
		if v2 then
			table.insert(list, v2)
		end
		if v and not v2 then
			table.insert(result, v)
		end
	end

	local text
	if next(list) then
		text = table.concat(list, " ")
	end

	return result, text
end

local normalizeTableFn = makeNormalizeTableFn({
	Configs = { fn = normalizeConfigs },
})

return function(p)
	if not p or type(p.Configs) ~= "table" then
		return {}, "Configs field is required and must be a table"
	end

	local tableFn, v = normalizeTableFn(p)

	local configs = tableFn and tableFn.Configs or {}
	return configs, v
end