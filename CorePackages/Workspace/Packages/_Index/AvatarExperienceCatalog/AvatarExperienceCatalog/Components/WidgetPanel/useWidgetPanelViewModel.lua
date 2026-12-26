local CollectionService = game:GetService("CollectionService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(parent.UIBlox)
local GridMetrics = UIBlox.App.Grid.GridMetrics

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local useNetworking = AvatarExperienceCommon.Hooks.useNetworking

local Impressions = require(parent.Impressions)
local Constants = Impressions.Constants

local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute

local WidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListInfoViewModel)
local useWidgetListInfoViewModel = require(AvatarExperienceCatalog.Components.ResultsList.useWidgetListInfoViewModel)
local getOrderedWidgets = require(AvatarExperienceCatalog.Components.ResultsList.getOrderedWidgets)
local WidgetListBreakPointEnum = require(AvatarExperienceCatalog.Components.ResultsList.WidgetListBreakPointEnum)
local getWidgetItemIdsFromWidgetInfo = require(AvatarExperienceCatalog.Utils.getWidgetItemIdsFromWidgetInfo)
local getBreakpointFromRowWidth = require(AvatarExperienceCatalog.Utils.getBreakpointFromRowWidth)
local getUIScaleFromTokens = require(AvatarExperienceCatalog.Utils.getUIScaleFromTokens)
local Constants2 = require(AvatarExperienceCatalog.Constants)
local WidgetConstants = require(AvatarExperienceCatalog.WidgetConstants)
local useOnRequestImpressionsSignal = require(AvatarExperienceCatalog.Components.Hooks.useOnRequestImpressionsSignal)

local useCatalogPageMonolithDependencies = require(AvatarExperienceCatalog.Providers.useCatalogPageMonolithDependencies)

local WidgetPanelView = require(script.Parent.WidgetPanelView)

local function useWidgetPanelViewModel(props)
	local context = props.context

	local tokens = useTokens()
	local uiScale = getUIScaleFromTokens(tokens)

	local state, setState = React.useState(0)
	local ref = React.useRef(nil)
	React.useEffect(function()
		return function()
			if ref.current then
				task.cancel(ref.current)
				ref.current = nil
			end
		end
	end, {})

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if not guiObject then
			return
		end
		local x = guiObject.AbsoluteSize.X
		if ref.current then
			task.cancel(ref.current)
		end
		ref.current = task.delay(0.2, function()
			ref.current = nil
			setState(x)
		end)
	end, {})

	local v = if props.rowWidth ~= nil then props.rowWidth else state
	local breakpoint
	if props.breakpoint ~= nil then
		breakpoint = props.breakpoint
	else
		breakpoint = getBreakpointFromRowWidth(if v > 0 then v else 0, uiScale)
	end

	local catalogPageMonolithDependencies = useCatalogPageMonolithDependencies()
	local catalogGridWidget = catalogPageMonolithDependencies.CatalogGridWidget
	local fetchWidgetInfo = catalogPageMonolithDependencies.fetchWidgetInfo
	local catalogAnalytics = catalogPageMonolithDependencies.catalogAnalytics

	local networking = useNetworking()
	React.useEffect(function()
		fetchWidgetInfo(networking, nil, context)
	end, { context, networking, fetchWidgetInfo })

	local ref2 = React.useRef(nil)
	local onRequestImpressionsSignal = useOnRequestImpressionsSignal()

	local avatarRoute = useAvatarRoute()
	local ref3 = React.useRef(nil)
	if ref3.current == nil then
		ref3.current = avatarRoute.current.key
	end
	local pageFilter = React.useCallback(function()
		return avatarRoute.current.key == ref3.current
	end, { avatarRoute })

	local ref4 = React.useRef({})
	local ref5 = React.useRef({})
	local onImpressionsDetected = React.useCallback(function(instances)
		local current = ref4.current
		local refCurrent = ref5.current
		for _, instance in instances do
			if not current[instance.Name] then
				local attribute = instance:GetAttribute(Constants.ItemIndex)
				local v = if typeof(attribute) == "number" then refCurrent[attribute] else nil

				if v ~= nil then
					catalogAnalytics.widgetInteractionV2(v, WidgetConstants.ActionType.IMPRESSION)
					current[instance.Name] = true
				end
			end
		end
	end, { catalogAnalytics })

	local collectObjectsFunc = React.useCallback(function(ancestor)
		local instances = CollectionService:GetTagged(WidgetConstants.WidgetExposureMetadata.TagName)
		if ancestor == nil then
			return {}
		end
		local result = {}
		for _, instance in instances do
			if instance:IsDescendantOf(ancestor) then
				table.insert(result, instance)
			end
		end
		return result
	end, {})

	local widgetListInfoViewModel = useWidgetListInfoViewModel(nil, context, breakpoint)

	local orderedWidgets
	if widgetListInfoViewModel and widgetListInfoViewModel.widgets then
		orderedWidgets = getOrderedWidgets(widgetListInfoViewModel.widgets)
	else
		orderedWidgets = {}
	end

	if #orderedWidgets == 0 then
		return { status = "hidden" }
	end

	local smallMetrics = GridMetrics.getSmallMetrics(v, Constants2.WIDGET_COLUMN_PADDING)

	local children = {}
	local current = {}

	for layoutOrder, orderedWidget in orderedWidgets do
		local widget = orderedWidget.widget
		local position = orderedWidget.position

		local previewColumns = math.max(widget.template.previewColumns or 1, 1)

		local widgetAnalyticsInfo = {
			requestId = widget.requestId,
			widgetPosition = position,
			widgetId = widget.id,
			widgetType = widget.type,
			widgetAbsPosition = (position - 1) * previewColumns,
			widgetItemIds = getWidgetItemIdsFromWidgetInfo(widget, previewColumns),
		}
		current[position] = widgetAnalyticsInfo

		children[widget.id] = React.createElement(View, {
			tag = "size-full-0 auto-y",
			LayoutOrder = layoutOrder,
		}, {
			Widget = React.createElement(catalogGridWidget, {
				widgetRow = position,
				widgetInfo = widget,
				itemsPerRow = previewColumns,
				rowCount = widget.template.previewRows,
				rowHeight = smallMetrics.itemWidth,
				itemSize = Vector2.new(smallMetrics.itemWidth, smallMetrics.itemWidth),
				widgetAnalyticsInfo = widgetAnalyticsInfo,
				itemDetailsPeekViewRefs = props.itemDetailsPeekViewRefs,
				rowWidth = if v > 0 then v else nil,
			}),
		})
	end

	ref5.current = current

	return {
		status = "visible",
		viewProps = {
			LayoutOrder = props.LayoutOrder,
			panelRef = ref2,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			onRequestImpressionsSignal = onRequestImpressionsSignal,
			pageFilter = pageFilter,
			onImpressionsDetected = onImpressionsDetected,
			collectObjectsFunc = collectObjectsFunc,
			children = children,
		},
	}
end

return useWidgetPanelViewModel