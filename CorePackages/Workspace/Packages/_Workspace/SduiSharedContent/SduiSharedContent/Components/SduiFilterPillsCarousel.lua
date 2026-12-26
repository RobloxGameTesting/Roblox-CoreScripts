local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local SduiCompat = require(parent.SduiCompat)

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameFilters = require(parent.GameFilters)
local FilterPillCarousel = GameFilters.FilterPillCarousel
local getOptionContextTag = GameFilters.getOptionContextTag

local UnifiedLogging = require(parent.UnifiedLogging)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local reportUnifiedLoggingImpressions = SduiCoreSystem.reportUnifiedLoggingImpressions
local SduiComponentType = SduiCoreSystem.SduiComponentType

local useCollectionAnalyticsContext = require(script.Parent.useCollectionAnalyticsContext)

local function buildSelectionsFromGroups(filterGroups)
	local selectedOptionIdsByFilterType = {}
	if not filterGroups then
		return selectedOptionIdsByFilterType
	end
	for _, filterGroup in filterGroups do
		if filterGroup.filterType and filterGroup.filterType ~= "" then
			selectedOptionIdsByFilterType[filterGroup.filterType] = filterGroup.selectedOptionId
				or filterGroup.defaultOptionId
		end
	end
	return selectedOptionIdsByFilterType
end

local function convertToFilterModel(filterGroup, selectedOptionId: string)
	local displayName = filterGroup.displayName
	local filterOptions = {}

	for _, option in filterGroup.options do
		table.insert(filterOptions, {
			optionId = option.optionId,
			optionDisplayName = option.displayName,
			optionContextTag = option.optionContextTag,
		})
		if option.optionId == selectedOptionId then
			displayName = option.displayName
		end
	end

	local inactiveOptionIds
	if filterGroup.inactiveOptionIds and #filterGroup.inactiveOptionIds > 0 then
		local inactiveOptionIdSet = {}
		for _, inactiveOptionId in filterGroup.inactiveOptionIds do
			inactiveOptionIdSet[inactiveOptionId] = true
		end
		inactiveOptionIds = inactiveOptionIdSet
	end

	return {
		filterId = filterGroup.filterId,
		filterType = filterGroup.filterType or "",
		filterDisplayName = filterGroup.displayName,
		filterOptions = filterOptions,
		defaultOptionId = filterGroup.defaultOptionId,
		selectedOptionId = selectedOptionId,
		selectedOptionDisplayName = displayName,
		inactiveOptionIds = inactiveOptionIds,
	}
end

local function SduiFilterPillsCarousel(props)
	local filterGroups = props.filterGroups
	local sduiContext = props.sduiContext
	local analyticsContext = props.analyticsContext

	local state, setState = React.useState(function()
		return buildSelectionsFromGroups(filterGroups)
	end)

	React.useEffect(function()
		if filterGroups then
			setState(buildSelectionsFromGroups(filterGroups))
		end
	end, { filterGroups })

	local ref = React.useRef(nil)

	local filters = React.useMemo(function()
		if not filterGroups then
			return {}
		end
		local result = {}
		for _, filterGroup in filterGroups do
			local filterType = filterGroup.filterType or ""
			local v = if filterType ~= "" then state[filterType] else nil
			table.insert(result, convertToFilterModel(filterGroup, v or filterGroup.defaultOptionId))
		end
		return result
	end, { filterGroups, state })

	local _, v = useCollectionAnalyticsContext(
		analyticsContext,
		SduiComponentType.FilterPillsCarousel,
		#filters,
		#filters,
		sduiContext,
		nil
	)

	local result = React.useMemo(function()
		local result = {}
		for itemPosition, filter in filters do
			table.insert(result, {
				id = filter.filterId,
				itemPosition = itemPosition,
				itemComponentType = "FilterPill",
				filterId = filter.filterId,
				selectedOptionId = filter.selectedOptionId or "",
				selectedOptionContextTag = getOptionContextTag(filter, filter.selectedOptionId),
			})
		end

		return result
	end, { filters })

	local sendImpressions = React.useCallback(
		function(p)
			reportUnifiedLoggingImpressions(
				sduiContext,
				p,
				result,
				v.current,
				nil,
				props.impressionEventName,
				props.skipItemImpressionsLog
			)
		end,
		{
			sduiContext,
			result,
			v,
			props.impressionEventName,
			props.skipItemImpressionsLog,
		}
	)

	local sendFilterClick = React.useCallback(
		function(
			buttonName: string,
			filterId: string,
			selectedOptionId: string,
			previousOptionId: string?,
			selectedOptionContextTag: string?,
			previousOptionContextTag: string?,
			isActive: boolean?
		)
			if props.onFilterClick then
				props.onFilterClick(nil, nil, {
					buttonName = buttonName,
					filterId = filterId,
					selectedOptionId = selectedOptionId,
					previousOptionId = previousOptionId,
					selectedOptionContextTag = selectedOptionContextTag,
					previousOptionContextTag = previousOptionContextTag,
					isActive = isActive,
				})
			end
		end,
		{ props.onFilterClick }
	)

	local onFilterApplied = React.useCallback(function(key: string, p: string)
		setState(function(p2)
			local joined = Cryo.Dictionary.join(p2, { [key] = p })
			if props.onFilterApplied then
				props.onFilterApplied(nil, nil, { filterSelections = joined })
			end
			return joined
		end)
	end, { props.onFilterApplied })

	local collectionPosition = if v.current then v.current.collectionPosition else 0

	if not filterGroups or #filterGroups == 0 then
		return nil
	end

	return React.createElement(View, {
		tag = props.tag,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		backgroundStyle = props.backgroundStyle,
	}, {
		Content = React.createElement(FilterPillCarousel, {
			title = props.title,
			filters = filters,
			sortIndex = collectionPosition,
			onFilterApplied = onFilterApplied,
			containerRef = ref,
			pageContext = sduiContext.routeName or sduiContext.appPage,
			dataUpdatedTimestamp = sduiContext.dataUpdatedTimestamp,
			scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
			sendImpressions = sendImpressions,
			sendFilterClick = sendFilterClick,
		}),
	})
end

return React.memo(SduiFilterPillsCarousel)