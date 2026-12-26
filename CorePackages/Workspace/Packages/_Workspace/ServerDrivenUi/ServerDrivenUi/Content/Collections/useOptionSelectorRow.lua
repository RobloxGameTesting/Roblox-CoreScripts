local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiComponentType = SduiCoreSystem.SduiComponentType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local SduiVariableItemWidthCarousel = require(ServerDrivenUi.Content.Collections.SduiVariableItemWidthCarousel)

local FFlagSduiOptionSelectorFeed = require(parent.SharedFlags).FFlagSduiOptionSelectorFeed

local FFlagSduiOptionSelectorRowSkipLoadingImpressions = require(parent.SharedFlags).FFlagSduiOptionSelectorRowSkipLoadingImpressions
local FFlagSduiOptionImpressionsEventName = require(parent.SharedFlags).FFlagSduiOptionImpressionsEventName
local FFlagSduiOptionSelectorHeaderComponent = require(parent.SharedFlags).FFlagSduiOptionSelectorHeaderComponent
local FFlagSduiSearchGuidedPills = require(parent.SharedFlags).FFlagSduiSearchGuidedPills
local FFlagSduiChartsSortDetailGenreFilter = require(parent.SharedFlags).FFlagSduiChartsSortDetailGenreFilter
local FFlagSduiOptionSelectorAnchorTag = require(parent.SharedFlags).FFlagSduiOptionSelectorAnchorTag

local FFlagSduiOptionSelectorSkipSelectedRefresh = require(parent.SharedFlags).FFlagSduiOptionSelectorSkipSelectedRefresh

local function useOptionSelectorRow(props, p)
	local sduiContext = props.sduiContext

	local state, setState = React.useState(nil)

	local pendingOption = (if FFlagSduiOptionSelectorFeed and p then p.pendingOption else nil)
		or state
		or props.selectedOption

	local ref = React.useRef(0)

	React.useEffect(function()
		setState(nil)
	end, { props.selectedOption })

	local callback = React.useCallback(
		function(selectedOption)
			if typeof(selectedOption) ~= "string" or selectedOption == "" then
				sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
					name = SduiComponentType.OptionSelectorCollection,
					message = `Invalid or missing option id: {selectedOption}`,
					propName = "optionId",
				}, sduiContext.appPage)
				return
			end

			if (if FFlagSduiOptionSelectorSkipSelectedRefresh then pendingOption else state) == selectedOption then
				return
			end

			local v = FFlagSduiChartsSortDetailGenreFilter
				or FFlagSduiSearchGuidedPills
				or FFlagSduiOptionSelectorFeed and p ~= nil
			local current
			if not v then
				setState(selectedOption)

				ref.current += 1
				current = ref.current
			end

			local v2 = if FFlagSduiOptionSelectorFeed and p
				then p.activate(function()
					return props.onOptionActivated(nil, nil, { selectedOption = selectedOption })
				end, selectedOption)
				else props.onOptionActivated(nil, nil, { selectedOption = selectedOption })

			if v then
				if v2 == nil then
					return
				end
				setState(selectedOption)

				ref.current += 1
				current = ref.current
			end

			if typeof(v2) ~= "table" or typeof(v2.finally) ~= "function" then
				sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
					name = SduiComponentType.OptionSelectorCollection,
					message = "onOptionActivated did not return a refresh promise",
					propName = "onOptionActivated",
				}, sduiContext.appPage)
				setState(nil)
				return
			end

			v2:finally(function()
				if ref.current == current then
					setState(nil)
				end
			end)
		end,
		{
			props.onOptionActivated,
			sduiContext,
			if not FFlagSduiOptionSelectorSkipSelectedRefresh then state else nil,
			ref,
			if FFlagSduiOptionSelectorSkipSelectedRefresh then pendingOption else nil,
			if FFlagSduiOptionSelectorFeed then p else nil,
		}
	)

	local items, v = React.useMemo(function()
		if not props.optionItemConfigs or not props.optionsData then
			sduiContext.dependencies.logger.reportError(SduiErrorType.InvalidProps, {
				componentType = SduiComponentType.OptionSelectorCollection,
				message = `Missing {not props.optionItemConfigs and "optionItemConfigs" or "optionsData"} prop`,
				propName = not props.optionItemConfigs and "optionItemConfigs" or "optionsData",
			}, sduiContext.appPage)

			return {}
		end

		local clones = {}
		local v = if FFlagSduiOptionSelectorAnchorTag then {} else nil

		for k, optionItemConfig in props.optionItemConfigs do
			local entry = props.optionsData[k]
			local id = if entry then entry.id else nil

			if FFlagSduiOptionSelectorAnchorTag and v then
				local anchorTag = if entry then entry.anchorTag else nil
				v[k] = if anchorTag ~= "" then anchorTag else nil
			end

			local clone = table.clone(optionItemConfig)

			clone.props = Cryo.Dictionary.join(optionItemConfig.props or {}, {
				isChecked = id ~= nil and id == pendingOption,
				onActivated = function()
					callback(id)
				end,
			})

			table.insert(clones, clone)
		end

		return clones, if FFlagSduiOptionSelectorAnchorTag then v else nil
	end, { props.optionItemConfigs, props.optionsData, pendingOption, callback })

	return React.createElement(SduiVariableItemWidthCarousel, {
		sduiContext = sduiContext,
		analyticsContext = props.analyticsContext,
		componentConfig = props.componentConfig,
		debugName = if props.debugName then `{props.debugName}.OptionSelector` else nil,
		index = props.index,
		layoutOrder = FFlagSduiOptionSelectorFeed and props.layoutOrder or 1,
		impressionEventName = if FFlagSduiOptionImpressionsEventName then props.optionImpressionEventName else nil,
		skipItemImpressionsLog = if FFlagSduiOptionImpressionsEventName then props.skipOptionItemImpressionsLog else nil,

		disableImpressionsDetector = if FFlagSduiOptionSelectorFeed and FFlagSduiOptionSelectorRowSkipLoadingImpressions and p
			then p.pendingOption ~= nil
			else nil,

		scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
		verticalScrollingFrameRef = props.verticalScrollingFrameRef,
		selectionOrderBase = props.selectionOrderBase,
		startRow = props.startRow,
		numUpdatesToDelayImpressions = props.numUpdatesToDelayImpressions,
		appCompositionEnabled = props.appCompositionEnabled,

		items = items,
		itemTags = if FFlagSduiOptionSelectorAnchorTag then v else nil,
		itemHeight = props.itemHeight,
		itemPadding = props.itemPadding,
		sideMargin = 0,
		scrollButtonsEnabled = props.scrollButtonsEnabled,
		headerComponent = if FFlagSduiOptionSelectorHeaderComponent then props.headerComponent else nil,
		title = props.title,
		subtitle = if FFlagSduiOptionSelectorFeed then props.subtitle else nil,
	}), state ~= nil
end

return useOptionSelectorRow