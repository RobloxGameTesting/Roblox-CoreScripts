local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local AppPageShell = require(parent.AppPageShell)
local AppCommonLib = require(parent.AppCommonLib)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local AppNavBar = require(parent.AppNavBar)

local SduiErrors = SduiCoreSystem.SduiErrors
local addSduiErrorContextFields = SduiCoreSystem.addSduiErrorContextFields
local SharedFlags = require(parent.SharedFlags)
local FFlagSduiIndividualFeedItemSpacing = SharedFlags.FFlagSduiIndividualFeedItemSpacing
local FFlagSduiErrorPaths = SharedFlags.FFlagSduiErrorPaths

local SduiFeedImpressionsDetector = require(SduiSharedUtilities.SduiFeedImpressionsDetector)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local SduiListContentAdapter = require(SduiSharedUtilities.SduiListContentAdapter)
local SduiListFeedContextProvider = require(SduiSharedUtilities.SduiListFeedContextProvider)
local SduiListRow = require(SduiSharedUtilities.SduiListRow)
local SduiListVideoAutoplay = require(SduiSharedUtilities.SduiListVideoAutoplay)
local getSpacingAfterFeedItem = require(SduiSharedUtilities.getSpacingAfterFeedItem)
local SduiPoolLayoutStoreWiring = require(SduiSharedUtilities.SduiPoolLayoutStoreWiring)
local SduiVerticalFeedRules = require(SduiSharedUtilities.SduiVerticalFeedRules)

local v = {}

local function createRenderEntry(data) -- 1 equivalent call inferred from this helper
	return function(config, index: number, componentType)
		return React.createElement(SduiListRow, {
			config = config,
			index = index,
			componentType = componentType,
			sduiContext = data.sduiContext,
			debugName = SduiVerticalFeedRules.getChildDebugName(
				SduiVerticalFeedRules.getChildKey(data.feedComponentType, index, componentType),
				data.impressionsTag
			),
			impressionsTag = data.impressionsTag,
			selectionBehaviorLeft = data.selectionBehaviorLeft,
			selectionBehaviorRight = data.selectionBehaviorRight,
			refreshSignal = data.refreshSignal,
			defaultFocusRef = data.defaultFocusRef,
		})
	end
end

local function renderBottomPadding(yOffset: number) -- 1 equivalent call inferred from this helper
	return function()
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, yOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
	end
end

local function useSduiPageListContent(data)
	local rootConfig = data.rootConfig
	local listContent = data.listContent
	local sduiContext = data.sduiContext
	local tokens = Foundation.Hooks.useTokens()
	local navBarPlacement = AppNavBar.useNavBarPlacement()

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if rootConfig and listContent then
				return (SduiListContentAdapter.readRootProps(p, rootConfig, listContent))
			end
			return nil
		end)
	end, { rootConfig, listContent })
	local signalState = SignalsReact.useSignalState(computed)

	if rootConfig ~= nil then
		rootConfig.analyticsContext.setLocalAnalyticsData(data.localAnalyticsData)
	end

	local configKey = data.configKey
	local refreshSignal = data.refreshSignal
	local defaultFocusRef = data.defaultFocusRef
	local videoPlaybackContext = sduiContext.videoPlaybackContext

	local viewportVideoAutoplayController =
		if videoPlaybackContext then videoPlaybackContext.viewportVideoAutoplayController else nil

	local v2 = if signalState then signalState.configs else v
	local lacksItemsProp = signalState ~= nil and signalState.lacksItemsProp
	local componentType = if rootConfig then rootConfig.componentType else nil
	local errorContext = if rootConfig then rootConfig.errorContext else nil
	local itemsProp = if listContent then listContent.itemsProp else nil

	React.useEffect(function()
		if lacksItemsProp and componentType ~= nil then
			local v = {
				componentType = componentType,
				name = componentType,
				message = `List content names {itemsProp}, which {componentType} lacks`,
			}
			if FFlagSduiErrorPaths then
				addSduiErrorContextFields(v, errorContext)
			end
			sduiContext.dependencies.logger.reportError(
				SduiErrors.SduiErrorType.FailedToBuildChildren,
				v,
				sduiContext.appPage
			)
		end
	end, { lacksItemsProp, componentType, itemsProp, sduiContext.appPage })
	local impressionsTag = signalState and signalState.impressionsTag or sduiContext.routeName or sduiContext.appPage

	local listContent2 = React.useMemo(
		function()
			local componentType = if rootConfig then rootConfig.componentType else ""
			local selectionBehaviors, selectionBehaviorRight = SduiVerticalFeedRules.getSelectionBehaviors(
				navBarPlacement,
				if signalState then signalState.selectionBehaviorLeft else nil,
				if signalState then signalState.selectionBehaviorRight else nil
			)

			local flag = listContent == nil or listContent.itemGapProp == nil
			local v = if flag then 0 else signalState and signalState.gapBetween or tokens.Gap.Large
			local gapAfterFirst = signalState and signalState.gapAfterFirst
			local v3 = signalState and signalState.samePoolGap or tokens.Gap.Large

			local getEntrySpacingAfter = if FFlagSduiIndividualFeedItemSpacing and not flag
				then function(p: number)
					return getSpacingAfterFeedItem(v, p, gapAfterFirst, v3, v2[p + 1]) or 0
				end
				else nil

			return SduiListContentAdapter.buildListContent({
				configs = v2,
				sduiContext = sduiContext,
				itemSpacing = if FFlagSduiIndividualFeedItemSpacing then 0 else v,
				getEntrySpacingAfter = getEntrySpacingAfter,
				onEntryWithoutComponentType = function(key: number)
					SduiVerticalFeedRules.reportChildWithoutComponentType(
						sduiContext,
						componentType,
						componentType,
						key,
						v2[key]
					)
				end,
				renderEntry = createRenderEntry({ -- inferred equivalent call
					sduiContext = sduiContext,
					feedComponentType = componentType,
					impressionsTag = impressionsTag,
					selectionBehaviorLeft = selectionBehaviors,
					selectionBehaviorRight = selectionBehaviorRight,
					refreshSignal = refreshSignal,
					defaultFocusRef = defaultFocusRef,
				}),
				footer = {
					key = "bottomPadding",
					render = renderBottomPadding( -- inferred equivalent call
						signalState and signalState.pageBottomPadding or SduiVerticalFeedRules.DEFAULT_BOTTOM_PADDING
					),
				},
			})
		end,
		{
			listContent,
			rootConfig,
			signalState,
			v2,
			impressionsTag,
			sduiContext,
			refreshSignal,
			defaultFocusRef,
			tokens,
			navBarPlacement,
		}
	)

	local sidecarSlot = React.useMemo(function()
		return {
			feedImpressions = React.createElement(SduiFeedImpressionsDetector, {
				sduiContext = sduiContext,
				feedItems = v2,
				impressionsTag = impressionsTag,
			}),
			poolLayoutStore = React.createElement(SduiPoolLayoutStoreWiring, { configKey = configKey }),
			videoAutoplay = if viewportVideoAutoplayController
				then React.createElement(SduiListVideoAutoplay, {
					viewportVideoAutoplayController = viewportVideoAutoplayController,
				})
				else nil,
		}
	end, { v2, impressionsTag, sduiContext, configKey, viewportVideoAutoplayController })

	local result = React.useMemo(function()
		return {
			contentMode = "List",
			content = {
				items = listContent2.items,
				itemSpacing = listContent2.itemSpacing,
				sidecarSlot = sidecarSlot,
				wrapper = SduiListFeedContextProvider,
			},
		}
	end, { listContent2, sidecarSlot })
	local hasScrollOnlyProp = signalState ~= nil and signalState.scrollOnlyProp ~= nil
	return if listContent == nil or lacksItemsProp or hasScrollOnlyProp then nil else result
end

return useSduiPageListContent