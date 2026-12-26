local variableItemWidthCarousel = script:FindFirstAncestor("VariableItemWidthCarousel")
local parent = variableItemWidthCarousel.Parent

local CollectionViews = require(parent.CollectionViews)
local React = require(parent.React)

local CarouselScrollButtons = CollectionViews.CarouselScrollButtons
local CollectionHeader = CollectionViews.CollectionHeader
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Responsive = require(parent.Responsive)
local useLastInput = Responsive.useLastInput
local usePreferredInput = Responsive.usePreferredInput
local useIsSpatial = Responsive.useIsSpatial
local useVariableItemWidthScrollHandlers = require(variableItemWidthCarousel.useVariableItemWidthScrollHandlers)

local FFlagSduiOptionSelectorHeaderComponent = require(parent.SharedFlags).FFlagSduiOptionSelectorHeaderComponent
local FFlagSduiComponentsUseFoundationTokens = require(parent.SharedFlags).FFlagSduiComponentsUseFoundationTokens

local FFlagLuaAppSearchPillPersonalizedRecommendationsEntryPoint = require(parent.SharedFlags).FFlagLuaAppSearchPillPersonalizedRecommendationsEntryPoint

local function areScrollButtonsEnabled(
	lastInput: string,
	preferredInput: string,
	flag: boolean,
	isSpatial: boolean
): boolean -- 1 equivalent call inferred from this helper
	if not flag then
		return false
	end

	return lastInput == Responsive.Input.Pointer and preferredInput ~= Responsive.Input.Directional or isSpatial
end

function VariableItemWidthCarousel(props, ref)
	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()
	local lastInput = useLastInput()
	local preferredInput = usePreferredInput()
	local isSpatial = useIsSpatial()

	local items = props.items
	local renderItem = props.renderItem
	local itemPadding = props.itemPadding
	local itemHeight = props.itemHeight
	local sideMargin = props.sideMargin or 0
	local calculateItemWidth = props.calculateItemWidth
	local scrollingFrameRef = props.scrollingFrameRef
	local v = props.title and props.title ~= ""
	local v2 = v or props.subtitle ~= nil or props.tooltipInfoText ~= nil
	local v3 = props.scrollButtonsEnabled and areScrollButtonsEnabled(lastInput, preferredInput, true, isSpatial) -- inferred equivalent call

	local children = React.useMemo(function()
		local result = {}
		for i, item in ipairs(items) do
			result[i] = renderItem(item, i)
		end
		return result
	end, { items, renderItem })

	local handleScrollLeft, handleScrollRight, leftScrollingEnabled, rightScrollingEnabled, fn = useVariableItemWidthScrollHandlers(
		items,
		itemPadding,
		calculateItemWidth,
		scrollingFrameRef,
		props.scrollSpeed
	)

	local callback = React.useCallback(function(scrollingFrame)
		fn()
		if props.onCanvasPositionChanged and scrollingFrame then
			props.onCanvasPositionChanged(scrollingFrame.CanvasPosition)
		end
	end, { fn, props.onCanvasPositionChanged })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = props.Position,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		ref = ref,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, sideMargin),
			PaddingRight = UDim.new(0, sideMargin),
		}),
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(
				0,
				if v2 or FFlagSduiOptionSelectorHeaderComponent and props.headerComponent ~= nil then props.headerContentPadding or tokens.Size.Size_400 else 0
			),
		}),

		Header = if FFlagSduiOptionSelectorHeaderComponent and props.headerComponent
			then props.headerComponent
			elseif v2 then React.createElement(CollectionHeader, {
				LayoutOrder = 1,
				title = props.title,
				subtitle = props.subtitle,
				tooltipInfoText = props.tooltipInfoText,
				onActivateInfoIcon = props.onActivateInfoIcon,
				tooltipSupportsVR = props.tooltipSupportsVR,
				tooltipSupportsTenFootUi = props.tooltipSupportsTenFootUi,
				hideButton = #items < 1 or props.hideHeaderButton or not v,
				onActivate = props.onActivateHeader,
				buttonText = props.headerButtonText,
				menuItems =
					if FFlagLuaAppSearchPillPersonalizedRecommendationsEntryPoint then props.headerMenuItems else nil,
			})
			else nil,

		ContentFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, itemHeight),
		}, {
			DynamicScrollingFrame = React.createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				CanvasSize = UDim2.new(0, 0, 0, itemHeight),
				ClipsDescendants = false,
				ElasticBehavior = Enum.ElasticBehavior.Always,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.X,
				Selectable = false,
				Size = UDim2.new(1, 0, 0, itemHeight),
				ZIndex = 1,
				ref = scrollingFrameRef,
				[React.Change.AbsoluteSize] = fn,
				[React.Change.CanvasPosition] = callback,
			}, {
				React.createElement(React.Fragment, nil, {
					React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						Padding = UDim.new(0, itemPadding),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					React.createElement(React.Fragment, nil, children),
				}),
			}),
			ScrollButtons = if v3
				then React.createElement(CarouselScrollButtons, {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 0),
					Size = UDim2.new(1, 2 * sideMargin, 0, itemHeight),
					ZIndex = 2,
					buttonOffsetFromEdge = tokens.Size.Size_200,
					handleScrollLeft = handleScrollLeft,
					handleScrollRight = handleScrollRight,
					leftScrollingEnabled = leftScrollingEnabled,
					rightScrollingEnabled = rightScrollingEnabled,
				})
				else nil,
		}),
	})
end

return React.forwardRef(VariableItemWidthCarousel)