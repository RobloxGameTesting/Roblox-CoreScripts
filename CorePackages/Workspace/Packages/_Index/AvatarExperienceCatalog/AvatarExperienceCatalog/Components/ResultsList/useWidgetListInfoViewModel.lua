local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Responsive = require(parent.Responsive)
local inputModeStore = Responsive.GetInputModeStore(false)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local FFlagAXNoCarouselsOnCatalogWithGamepad = require(AvatarExperienceCatalog.Flags.FFlagAXNoCarouselsOnCatalogWithGamepad)
local FFlagAXHeroUnitActionButton = AvatarExperienceFlags.FFlagAXHeroUnitActionButton

local WidgetListInfo = require(AvatarExperienceCatalog.Models.WidgetListInfo)

local WidgetListInfoViewModel = require(script.Parent.WidgetListInfoViewModel)

local WidgetListBreakPointEnum = require(script.Parent.WidgetListBreakPointEnum)

local itemFooters = {
	{ contentType = "ItemName" },
	{ contentType = "Price" },
	{ contentType = "AgentName" },
}
local v = {
	type = "Carousel",
	numItemsToShow = 12,
	itemFooters = itemFooters,
	previewRows = { default = 1 },
	previewColumns = { default = 3, medium = 4, large = 5, xLarge = 7, x2Large = 9 },
}

local v2 = {
	type = "ItemGroup",
	itemFooters = itemFooters,
	previewRows = { default = 1 },
	previewColumns = { default = 3, medium = 4, large = 5, xLarge = 7, x2Large = 9 },
}

local data = {
	type = "HeroUnit",
	itemFooters = itemFooters,
	previewRows = { default = 1 },
	previewColumns = { default = 3, medium = 4, large = 5, xLarge = 7, x2Large = 9 },
}

local dict = {
	Default = "default",
	XSmall = "xSmall",
	Small = "small",
	Medium = "medium",
	Large = "large",
	XLarge = "xLarge",
	X2Large = "x2Large",
	Landscape = "landscape",
	Portrait = "portrait",
}

local dict2 = {
	Dark = "dark",
	Light = "light",
	Default = "default",
}

local function getQueryStringForSearchWidgets(searchesParameter): string?
	if not searchesParameter or not searchesParameter.searchKeyword then
		return nil
	end

	local selectedTopics = { searchesParameter.searchKeyword }
	if searchesParameter.sortAndFilters and searchesParameter.sortAndFilters.SelectedTopics then
		for _, selectedTopic in searchesParameter.sortAndFilters.SelectedTopics do
			table.insert(selectedTopics, 1, selectedTopic)
		end
	end

	return table.concat(selectedTopics, " ")
end

local function getDefaultItemGroupTemplate(configuration) -- 1 equivalent call inferred from this helper
	if configuration and configuration.defaultItemGroupTemplate then
		return Cryo.Dictionary.join(v2, configuration.defaultItemGroupTemplate)
	elseif configuration and configuration.defaultTemplate then
		return Cryo.Dictionary.join(v2, configuration.defaultTemplate)
	end
	return v2
end

local function getDefaultCarouselTemplate(configuration) -- 1 equivalent call inferred from this helper
	if configuration and configuration.defaultItemCarouselTemplate then
		return Cryo.Dictionary.join(v, configuration.defaultItemCarouselTemplate)
	end
	return v
end

local function getResponsiveValue(p, key: string?) -- 10 equivalent calls inferred from this helper
	if not p then
		return nil
	end
	local key2 = if key and dict[key] then dict[key] else "default"
	return if p[key2] then p[key2] else p.default
end

local function getThemeValue(backgroundLayers, key: string?) -- 1 equivalent call inferred from this helper
	if not backgroundLayers then
		return nil
	end
	local key2 = if key and dict2[key] then dict2[key] else "default"
	return if backgroundLayers[key2] then backgroundLayers[key2] else backgroundLayers.default
end

local function colorToColor3(color): Color3 -- 1 equivalent call inferred from this helper
	return Color3.new(color.r, color.g, color.b)
end

local function pointToVector2(responsiveValue): Vector2 -- 1 equivalent call inferred from this helper
	return Vector2.new(responsiveValue.x, responsiveValue.y)
end

local function pointToUDim2(responsiveValue): UDim2
	return UDim2.fromOffset(responsiveValue.x, responsiveValue.y)
end

local function formatResponsivePointToVector(anchorPoint, p: string?) -- 1 equivalent call inferred from this helper
	local responsiveValue = getResponsiveValue(anchorPoint, p) -- inferred equivalent call
	return pointToVector2(responsiveValue or { x = 0, y = 0 })
end

local function formatResponsivePointToUDim2(position, p: string?) -- 1 equivalent call inferred from this helper
	local responsiveValue = getResponsiveValue(position, p) -- inferred equivalent call
	return pointToUDim2(responsiveValue or { x = 0, y = 0 })
end

local function formatColorSequence(colorSequence): ColorSequence
	local colorSequenceKeypoints = {}
	for _, item in colorSequence do
		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(item.time, colorToColor3(item.color)))
	end
	return ColorSequence.new(colorSequenceKeypoints)
end

local function formatNumberSequence(transparency): NumberSequence?
	if type(transparency) == "number" then
		return NumberSequence.new(transparency)
	end
	if #transparency == 0 then
		return nil
	end
	local numberSequenceKeypoints = {}
	for _, v in transparency do
		table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(v.time, v.number))
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local function formatImageBackground(data, p: string?)
	local anchorPoint
	if data.anchorPoint then
		anchorPoint = formatResponsivePointToVector(data.anchorPoint, p) -- inferred equivalent call
	end

	local position = if data.position then formatResponsivePointToUDim2(data.position, p) else nil -- inferred equivalent call

	return {
		type = "ImageBackground",
		resourceIdentifier = if data.resourceIdentifier then getResponsiveValue(data.resourceIdentifier, p) else nil, -- inferred equivalent call

		color = if data.color then colorToColor3(data.color) else nil, -- inferred equivalent call
		anchorPoint = anchorPoint,
		position = position,
		transparency = if data.transparency then getResponsiveValue(data.transparency, p) else nil, -- inferred equivalent call
	}
end

local function formatGradientBackground(data)
	return {
		type = "GradientBackground",
		colorSequence = formatColorSequence(data.colorSequence),
		rotation = data.rotation,
		transparency = if data.transparency then formatNumberSequence(data.transparency) else nil,

		offset = if data.offset then pointToVector2(data.offset) else nil, -- inferred equivalent call
	}
end

local function getFormattedBackgroundLayers(backgroundLayers, p: string, p2: string?)
	local themeValue = getThemeValue(backgroundLayers, p2) or {} -- inferred equivalent call
	local backgrounds = {}
	for _, data in themeValue do
		if data.type == "ImageBackground" then
			table.insert(backgrounds, formatImageBackground(data, p))
		elseif data.type == "GradientBackground" then
			table.insert(backgrounds, formatGradientBackground(data))
		end
	end
	return backgrounds
end

local function formatCardStyle(cardStyle, p: string, p2: string?) -- 3 equivalent calls inferred from this helper
	return {
		backgroundLayers =
			if cardStyle.backgroundLayers then getFormattedBackgroundLayers(cardStyle.backgroundLayers, p, p2) else nil,

		thumbnailAspectRatio = cardStyle.thumbnailAspectRatio,
	}
end

local function formatWidgetStyle(widgetStyle, p: string, p2: string?) -- 3 equivalent calls inferred from this helper
	return {
		backgroundLayers = if widgetStyle.backgroundLayers
			then getFormattedBackgroundLayers(widgetStyle.backgroundLayers, p, p2)
			else nil,
	}
end

local function formatWidgetTemplateAsItemGroup(data, p: string, name: string?)
	local responsiveValue = getResponsiveValue(data.previewColumns, p) or 1 -- inferred equivalent call
	local responsiveValue2 = getResponsiveValue(data.previewRows, p) or 1 -- inferred equivalent call
	return {
		type = "ItemGroup",
		seeAllButton = data.seeAllButton,
		title = data.title,
		localizedTitle = data.localizedTitle,
		description = data.description,
		localizedDescription = data.localizedDescription,
		itemFooters = data.itemFooters,
		widgetStyle = if data.widgetStyle then formatWidgetStyle(data.widgetStyle, p, name) else nil, -- inferred equivalent call
		cardStyle = if data.cardStyle then formatCardStyle(data.cardStyle, p, name) else nil, -- inferred equivalent call
		previewRows = responsiveValue2,
		previewColumns = responsiveValue,
	}
end

local function formatWidgetTemplateAsCarousel(data, p: string, name: string?)
	local responsiveValue = getResponsiveValue(data.previewColumns, p) or 1 -- inferred equivalent call
	local responsiveValue2 = getResponsiveValue(data.previewRows, p) or 1 -- inferred equivalent call
	return {
		type = "Carousel",
		numItemsToShow = data.numItemsToShow,
		seeAllButton = data.seeAllButton,
		title = data.title,
		localizedTitle = data.localizedTitle,
		description = data.description,
		localizedDescription = data.localizedDescription,
		itemFooters = data.itemFooters,
		widgetStyle = if data.widgetStyle then formatWidgetStyle(data.widgetStyle, p, name) else nil, -- inferred equivalent call
		cardStyle = if data.cardStyle then formatCardStyle(data.cardStyle, p, name) else nil, -- inferred equivalent call
		previewRows = responsiveValue2,
		previewColumns = responsiveValue,
	}
end

local function formatWidgetTemplateAsHeroUnit(data, p: string, name: string?)
	local responsiveValue = getResponsiveValue(data.previewColumns, p) or 1 -- inferred equivalent call
	local responsiveValue2 = getResponsiveValue(data.previewRows, p) or 1 -- inferred equivalent call
	return {
		type = "HeroUnit",
		numItemsToShow = data.numItemsToShow,
		seeAllButton = data.seeAllButton,
		title = data.title,
		localizedTitle = data.localizedTitle,
		description = data.description,
		localizedDescription = data.localizedDescription,
		itemFooters = data.itemFooters,
		widgetStyle = if data.widgetStyle then formatWidgetStyle(data.widgetStyle, p, name) else nil, -- inferred equivalent call
		cardStyle = if data.cardStyle then formatCardStyle(data.cardStyle, p, name) else nil, -- inferred equivalent call
		previewRows = responsiveValue2,
		previewColumns = responsiveValue,
		availableUntil = data.availableUntil,
		button = if FFlagAXHeroUnitActionButton then data.button else nil,
	}
end

local function mergeCardStyle(cardStyle, cardStyle2)
	if not cardStyle and not cardStyle2 then
		return nil
	end
	local thumbnailAspectRatio = if cardStyle2 then cardStyle2.thumbnailAspectRatio else nil
	local thumbnailAspectRatio2 = if cardStyle then cardStyle.thumbnailAspectRatio else nil
	return {
		thumbnailAspectRatio = if thumbnailAspectRatio == nil then thumbnailAspectRatio2 else thumbnailAspectRatio,

		backgroundLayers = Cryo.Dictionary.join(
			if cardStyle and cardStyle.backgroundLayers then cardStyle.backgroundLayers else {},
			if cardStyle2 and cardStyle2.backgroundLayers then cardStyle2.backgroundLayers else {}
		),
	}
end

local function mergeWidgetStyle(widgetStyle, widgetStyle2)
	if not widgetStyle and not widgetStyle2 then
		return nil
	end
	return {
		backgroundLayers = Cryo.Dictionary.join(
			if widgetStyle and widgetStyle.backgroundLayers then widgetStyle.backgroundLayers else {},
			if widgetStyle2 and widgetStyle2.backgroundLayers then widgetStyle2.backgroundLayers else {}
		),
	}
end

local function mergeItemGroupTemplates(defaultItemGroupTemplate, template)
	return {
		type = "ItemGroup",
		seeAllButton =
			if template.seeAllButton == nil then defaultItemGroupTemplate.seeAllButton else template.seeAllButton,
		title = if template.title == nil then defaultItemGroupTemplate.title else template.title,
		localizedTitle =
			if template.localizedTitle == nil then defaultItemGroupTemplate.localizedTitle else template.localizedTitle,
		description = if template.description == nil then defaultItemGroupTemplate.description else template.description,
		localizedDescription = if template.localizedDescription == nil
			then defaultItemGroupTemplate.localizedDescription
			else template.localizedDescription,
		itemFooters = if template.itemFooters == nil then defaultItemGroupTemplate.itemFooters else template.itemFooters,
		widgetStyle = mergeWidgetStyle(defaultItemGroupTemplate.widgetStyle, template.widgetStyle),
		cardStyle = mergeCardStyle(defaultItemGroupTemplate.cardStyle, template.cardStyle),
		previewRows = Cryo.Dictionary.join(defaultItemGroupTemplate.previewRows or {}, template.previewRows or {}),
		previewColumns = Cryo.Dictionary.join(
			defaultItemGroupTemplate.previewColumns or {},
			template.previewColumns or {}
		),
	}
end

local function mergeCarouselTemplates(defaultCarouselTemplate, template)
	return {
		type = "Carousel",
		numItemsToShow =
			if template.numItemsToShow == nil then defaultCarouselTemplate.numItemsToShow else template.numItemsToShow,
		seeAllButton =
			if template.seeAllButton == nil then defaultCarouselTemplate.seeAllButton else template.seeAllButton,
		title = if template.title == nil then defaultCarouselTemplate.title else template.title,
		localizedTitle =
			if template.localizedTitle == nil then defaultCarouselTemplate.localizedTitle else template.localizedTitle,
		description = if template.description == nil then defaultCarouselTemplate.description else template.description,
		localizedDescription = if template.localizedDescription == nil
			then defaultCarouselTemplate.localizedDescription
			else template.localizedDescription,
		itemFooters = if template.itemFooters == nil then defaultCarouselTemplate.itemFooters else template.itemFooters,
		widgetStyle = mergeWidgetStyle(defaultCarouselTemplate.widgetStyle, template.widgetStyle),
		cardStyle = mergeCardStyle(defaultCarouselTemplate.cardStyle, template.cardStyle),
		previewRows = Cryo.Dictionary.join(defaultCarouselTemplate.previewRows or {}, template.previewRows or {}),
		previewColumns = Cryo.Dictionary.join(
			defaultCarouselTemplate.previewColumns or {},
			template.previewColumns or {}
		),
	}
end

local function mergeHeroUnitTemplates(data, template)
	return {
		type = "HeroUnit",
		numItemsToShow = if template.numItemsToShow == nil then data.numItemsToShow else template.numItemsToShow,
		seeAllButton = if template.seeAllButton == nil then data.seeAllButton else template.seeAllButton,
		title = if template.title == nil then data.title else template.title,
		localizedTitle = if template.localizedTitle == nil then data.localizedTitle else template.localizedTitle,
		description = if template.description == nil then data.description else template.description,
		localizedDescription =
			if template.localizedDescription == nil then data.localizedDescription else template.localizedDescription,
		itemFooters = if template.itemFooters == nil then data.itemFooters else template.itemFooters,
		widgetStyle = mergeWidgetStyle(data.widgetStyle, template.widgetStyle),
		cardStyle = mergeCardStyle(data.cardStyle, template.cardStyle),
		previewRows = Cryo.Dictionary.join(data.previewRows or {}, template.previewRows or {}),
		previewColumns = Cryo.Dictionary.join(data.previewColumns or {}, template.previewColumns or {}),
		availableUntil = if template.availableUntil == nil then data.availableUntil else template.availableUntil,
		button = if FFlagAXHeroUnitActionButton
			then (if template.button == nil then data.button else template.button)
			else nil,
	}
end

local function convertCarouselTemplateToItemGroupTemplate(template) -- 1 equivalent call inferred from this helper
	local clone = table.clone(template)
	clone.type = "ItemGroup"
	clone.numItemsToShow = nil
	return clone
end

local function formatWidgetListStateToWidgetListInfoViewModel(data2, p: string, name: string?, signalState: string?)
	local v = { configuration = {}, widgets = {} }
	local configuration = if data2 then data2.Configuration else nil

	local v3 = if FFlagAXNoCarouselsOnCatalogWithGamepad then signalState ~= Responsive.Input.Directional else nil

	local defaultCarouselTemplate = getDefaultCarouselTemplate(configuration) -- inferred equivalent call
	local defaultItemGroupTemplate = getDefaultItemGroupTemplate(configuration) -- inferred equivalent call
	if data2 and data2.Details then
		for k, detail in data2.Details do
			local template
			if FFlagAXNoCarouselsOnCatalogWithGamepad then
				template = if detail.template.type == "Carousel" and not v3
					then convertCarouselTemplateToItemGroupTemplate(detail.template) -- inferred equivalent call
					else detail.template
			end

			local template2 = if FFlagAXNoCarouselsOnCatalogWithGamepad then template else detail.template
			local kind = template2.type
			local isCarousel = kind == "Carousel"
			local isHeroUnit = kind == "HeroUnit"

			local template3
			if isHeroUnit then
				template3 = formatWidgetTemplateAsHeroUnit(
					mergeHeroUnitTemplates(data, template2),
					p,
					name
				)
			elseif isCarousel then
				template3 = formatWidgetTemplateAsCarousel(
					mergeCarouselTemplates(defaultCarouselTemplate, template2),
					p,
					name
				)
			else
				template3 = formatWidgetTemplateAsItemGroup(
					mergeItemGroupTemplates(defaultItemGroupTemplate, template2),
					p,
					name
				)
			end

			v.widgets[k] = {
				id = detail.id,
				type = detail.type,
				content = detail.content,
				tagId = detail.tagId,
				template = template3,
				requestId = data2.RequestId,
			}
		end
	end
	if configuration then
		v.configuration.customizedDataMap = configuration.customizedDataMap
	end

	v.configuration.defaultItemGroupTemplate = formatWidgetTemplateAsItemGroup(defaultItemGroupTemplate, p, name)

	v.configuration.defaultItemCarouselTemplate = formatWidgetTemplateAsCarousel(defaultCarouselTemplate, p, name)

	return v
end

local function useWidgetListInfoViewModel(key: string?, key2: string?, direction)
	local v = direction or WidgetListBreakPointEnum.Default

	local signalState =
		if FFlagAXNoCarouselsOnCatalogWithGamepad then useSignalState(inputModeStore.getLastInputType) else nil

	local callback = React.useCallback(function(p)
		local searchesParameters = p.SearchesParameters
		local searchesParameter = searchesParameters[key]
		local hasSearchKeyword = searchesParameter and searchesParameter.searchKeyword ~= nil
		local queryString = getQueryStringForSearchWidgets(searchesParameter)
		if hasSearchKeyword then
			return p.AvatarExperience.Common.Widgets.SearchPageWidgetInfo[queryString]
		elseif key2 then
			return p.AvatarExperience.Common.Widgets.ContextWidgetInfo[key2]
		end
		return p.AvatarExperience.Common.Widgets.WidgetInfo
	end, { key, key2 })

	local data = useSelector(callback)
	local tokens = useTokens()
	local result = React.useMemo(
		function()
			return formatWidgetListStateToWidgetListInfoViewModel(
				data,
				v,
				tokens.Config.ColorMode.Name,
				if FFlagAXNoCarouselsOnCatalogWithGamepad then signalState else nil
			)
		end,
		{
			tokens.Config.ColorMode.Name,
			data,
			v,
			if FFlagAXNoCarouselsOnCatalogWithGamepad then signalState else nil,
		}
	)

	return result
end

return useWidgetListInfoViewModel