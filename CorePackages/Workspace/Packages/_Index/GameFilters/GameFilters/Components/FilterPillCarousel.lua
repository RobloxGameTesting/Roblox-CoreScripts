local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local React = require(parent.React)
local ScreenSizeImpressionsTracker = require(parent.Impressions).ScreenSizeImpressionsTracker
local FrameBoundsImpressionsTracker = require(parent.Impressions).FrameBoundsImpressionsTracker
local VariableItemWidthCarousel = require(parent.VariableItemWidthCarousel).VariableItemWidthCarousel

local useCollectionImpressionsSignal = require(parent.CollectionViews).useCollectionImpressionsSignal
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FilterPill = require(GameFilters.Components.FilterPill)
local FFlagLuaAppUseFrameBoundsImpressions = require(parent.SharedFlags).FFlagLuaAppUseFrameBoundsImpressions

local FilterCallbackTypes = require(GameFilters.FilterCallbackTypes)

local function FilterPillCarousel(props)
	local tokens = useTokens()

	local state, setState = React.useState({})

	local ref = React.useRef(nil)

	local impressionsTag = "FilterPillCarousel_" .. props.sortIndex

	local scrollViewPositionChangedSignal, onCanvasPositionChanged = useCollectionImpressionsSignal(props.scrollViewPositionChangedSignal)

	local sendImpressions = props.sendImpressions

	local callback = React.useCallback(function()
		local bodyMedium = tokens.Typography.BodyMedium
		local muted = tokens.Color.Content.Muted

		return React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = props.title,
			Size = UDim2.new(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			FontFace = normalizeFontFace(bodyMedium.Font),
			TextSize = bodyMedium.FontSize,
			TextTransparency = muted.Transparency,
			TextColor3 = muted.Color3,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.SplitWord,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1,
		})
	end, { props.title, tokens })

	local title = (not props.title or props.title == "") and "" or callback

	local renderItem = React.useCallback(function(filter, index: number)
		return React.createElement(FilterPill, {
			analyticsInfo = props.analyticsInfo,
			filter = filter,
			impressionsTag = impressionsTag,
			index = index,
			onFilterApplied = props.onFilterApplied,
			onAbsoluteSizeChanged = function(guiObject)
				if guiObject then
					setState(Cryo.Dictionary.join(state, { [index] = guiObject.AbsoluteSize.X }))
				end
			end,
			pageContext = props.pageContext,
			sendFilterClick = props.sendFilterClick,
		})
	end, {
		props.analyticsInfo,
		impressionsTag,
		props.onFilterApplied,
		state,
		props.pageContext,
		props.sendFilterClick,
	})

	local calculateItemWidth = React.useCallback(function(key: number)
		return state[key] or 0
	end, { state })

	return React.createElement(React.Fragment, nil, {
		FilterCarousel = React.createElement(VariableItemWidthCarousel, {
			title = title,
			items = props.filters,
			renderItem = renderItem,
			onCanvasPositionChanged = onCanvasPositionChanged,
			calculateItemWidth = calculateItemWidth,
			itemHeight = tokens.Size.Size_800,
			headerContentPadding = tokens.Padding.XSmall,
			itemPadding = tokens.Padding.XSmall,
			sideMargin = props.sideMargin,
			LayoutOrder = props.sortIndex,
			scrollButtonEnabled = true,
			scrollingFrameRef = ref,
			ref = props.containerRef,
		}),
		ImpressionsTracker = React.createElement(
			if FFlagLuaAppUseFrameBoundsImpressions then FrameBoundsImpressionsTracker else ScreenSizeImpressionsTracker,
			{
				impressionsTag = impressionsTag,
				pageContext = props.pageContext,
				parentRef = ref,
				scrollViewPositionChangedSignal = scrollViewPositionChangedSignal,
				sendImpressions = sendImpressions,
				dataUpdatedTimestamp = props.dataUpdatedTimestamp,
			}
		),
	})
end

return FilterPillCarousel