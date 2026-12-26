local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local CollectionViews = require(parent.CollectionViews)
local CollectionGrid = CollectionViews.CollectionGrid

local GuiService = game:GetService("GuiService")
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local showMoreClickEvent = require(parent.DiscoveryAnalytics).Events.showMoreClickEvent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local FIntLuaAppGameGridRevealMoreButtonGapPx = require(parent.SharedFlags).FIntLuaAppGameGridRevealMoreButtonGapPx

local function isPositive(value: number?): boolean -- 2 equivalent calls inferred from this helper
	return value ~= nil and value > 0
end

local function getTotalRowsInGrid(itemCount: number, itemsPerRow: number, maxNumRows: number?) -- 1 equivalent call inferred from this helper
	if itemsPerRow <= 0 then
		return nil
	end

	local v = math.ceil(itemCount / itemsPerRow)
	if maxNumRows ~= nil and maxNumRows > 0 then
		v = math.min(v, maxNumRows)
	end
	return v
end

local function getInitialVisibleRowsInGrid(initialFeedVisibleRows: number?, startRow: number?): (number?, boolean) -- 1 equivalent call inferred from this helper
	if initialFeedVisibleRows == nil or startRow == nil then
		return nil, false
	end

	local difference = initialFeedVisibleRows - (startRow - 1)
	if difference <= 0 then
		return nil, true
	end

	return difference, false
end

local function SduiCollectionGridRevealRows(props)
	local totalRowsInGrid = getTotalRowsInGrid(props.itemCount, props.itemsPerRow, props.maxNumRows) -- inferred equivalent call

	local positive = isPositive(props.initialFeedVisibleRows) and isPositive(props.visibleRowsPerReveal) -- inferred equivalent call

	local initialVisibleRowsInGrid, v = getInitialVisibleRowsInGrid(props.initialFeedVisibleRows, props.startRow) -- inferred equivalent call
	local state, setState = React.useState(initialVisibleRowsInGrid)

	React.useEffect(
		function()
			setState(initialVisibleRowsInGrid)
		end,
		{
			initialVisibleRowsInGrid,
			props.initialFeedVisibleRows,
			props.visibleRowsPerReveal,
			props.startRow,
			props.sduiContext.dataUpdatedTimestamp,
		}
	)

	React.useEffect(
		function()
			if positive and v then
				DiscoveryEventErrorLogger.reportError(
					"SduiCollectionGridRevealRowsInvalidFeedThreshold",
					"Unable to reveal CollectionGrid rows because the grid starts after the feed threshold",
					{
						initialFeedVisibleRows = props.initialFeedVisibleRows,
						startRow = props.startRow,
					}
				)
			end
		end,
		{
			positive,
			v,
			props.initialFeedVisibleRows,
			props.startRow,
		}
	)

	local v2 = positive and not v and totalRowsInGrid ~= nil and state ~= nil

	local previousVisibleRows = if v2 then math.min(state, totalRowsInGrid) else nil

	local v3 = v2 and totalRowsInGrid > previousVisibleRows
	local displayedRowCount = if v3 then previousVisibleRows else nil
	React.useLayoutEffect(function()
		props.setDisplayedRowCount(displayedRowCount)
	end, { props.setDisplayedRowCount, displayedRowCount })

	React.useEffect(function()
		local setDisplayedRowCount = props.setDisplayedRowCount
		return function()
			setDisplayedRowCount(nil)
		end
	end, { props.setDisplayedRowCount })

	local containerRef = ReactFocusNavigation.useMostRecentFocusBehavior(props.setContainerFrame)
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("collectionId", props.analyticsContext)
	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("collectionPosition", props.analyticsContext)
	local onActivated = React.useCallback(
		function()
			if previousVisibleRows == nil or totalRowsInGrid == nil or props.visibleRowsPerReveal == nil then
				return
			end

			if GuiService.SelectedCoreObject ~= nil and props.containerFrame ~= nil then
				focusGuiObject(props.containerFrame)
			end

			local newVisibleRows = math.min(previousVisibleRows + props.visibleRowsPerReveal, totalRowsInGrid)
			setState(newVisibleRows)

			if typeof(analyticsFieldInAncestors) == "string" and typeof(analyticsFieldInAncestors2) == "number" then
				showMoreClickEvent(props.sduiContext.appPage or props.sduiContext.routeName or "", {
					topicId = analyticsFieldInAncestors,
					sortIndex = analyticsFieldInAncestors2,
					previousVisibleRows = previousVisibleRows,
					newVisibleRows = newVisibleRows,
					visibleRowsPerReveal = props.visibleRowsPerReveal,
					totalNumberOfRows = totalRowsInGrid,
				})
			else
				DiscoveryEventErrorLogger.reportError(
					"SduiCollectionGridRevealRowsMissingAnalytics",
					"Revealed CollectionGrid rows without valid collection analytics",
					{
						topicId = analyticsFieldInAncestors,
						sortIndex = analyticsFieldInAncestors2,
					}
				)
			end
		end,
		{
			totalRowsInGrid,
			focusGuiObject,
			props.containerFrame,
			props.sduiContext,
			props.visibleRowsPerReveal,
			analyticsFieldInAncestors2,
			analyticsFieldInAncestors,
			previousVisibleRows,
		}
	)

	local element = React.createElement(getSduiComponentWrapper(props.revealRowsComponent), {
		componentConfig = props.revealRowsComponent,
		sduiContext = props.sduiContext,
		debugName = "SduiCollectionGridRevealRows.RevealRowsComponent",
		extraLocalProps = {
			onActivated = onActivated,
			layoutOrder = 2,
			zIndex = 1,
		},
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.gridProps.LayoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, FIntLuaAppGameGridRevealMoreButtonGapPx),
		}),
		CollectionGrid = React.createElement(
			CollectionGrid,
			Cryo.Dictionary.join(props.gridProps, {
				containerRef = containerRef,
				LayoutOrder = 1,
				ZIndex = if v2 then 2 else props.gridProps.ZIndex,
				maxNumRows = if v2 then previousVisibleRows else props.gridProps.maxNumRows,
			})
		),
		RevealMoreButton = if v3 then element else nil,
	})
end

return React.memo(SduiCollectionGridRevealRows)