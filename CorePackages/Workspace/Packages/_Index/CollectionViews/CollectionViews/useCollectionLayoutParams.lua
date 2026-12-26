local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local Display = require(parent.Display)

local RoactUtils = require(parent.RoactUtils)
local useStore = RoactUtils.Hooks.RoactRodux.useStore

local CollectionLayoutCalculators = require(CollectionViews.CollectionLayoutCalculators)
local calculateItemWidth = require(CollectionViews.calculateItemWidth)
local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)

local FFlagLuaAppLayoutParamsInContext = require(parent.SharedFlags).FFlagLuaAppLayoutParamsInContext
local FFlagSduiComponentsUseFoundationTokens = require(parent.SharedFlags).FFlagSduiComponentsUseFoundationTokens

local defineFastFlag = game:DefineFastFlag("LuaAppUseDisplayStoreForCollectionLayoutParams", false)

local function useCollectionLayoutParams(p, instance, flag: boolean?, data, p2, current: Vector2?)
	local store = useStore()

	local size = if defineFastFlag
		then Display.GetDisplayStore(false).getViewportSize(false) or Vector2.new(0, 0)
		else store:getState().ScreenSize or Vector2.new(0, 0)
	local v = p2 or CollectionLayoutCalculators
	local sideMargin = data and data.sideMargin or nil
	local columnGap = data and data.columnGap or nil
	local numColumns = data and data.numColumns or nil
	local fractionalItemAmount = data and data.fractionalItemAmount or nil
	local loadMoreThreshold = data and data.loadMoreThreshold or nil
	local verticalPadding = data and data.verticalPadding or nil

	local tokens = if FFlagLuaAppLayoutParamsInContext or FFlagSduiComponentsUseFoundationTokens
		then useTokens()
		else useDesignTokens()
	local preferredInput = usePreferredInput()

	local verticalPadding2 = verticalPadding or v.calculateVerticalPadding(tokens, p)
	local maxTilesToShow = v.calculateMaxTilesToShow(preferredInput)

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = current or size
	end
	local x = ref.current.X

	local sideMargin2, setSideMargin = React.useState(function()
		return sideMargin or v.calculateSideMargin(x, tokens, size.X)
	end)
	local columnGap2, setColumnGap = React.useState(function()
		return columnGap or v.calculateColumnGap(x, tokens, size.X)
	end)
	local fractionalItemAmount2, setFractionalItemAmount = React.useState(function()
		return fractionalItemAmount or v.calculateFractionalItemAmount(p, preferredInput)
	end)
	local numColumns2, setNumColumns = React.useState(function()
		return numColumns or v.calculateNumColumns(x, sideMargin2, columnGap2, p, tokens)
	end)
	local loadMoreThreshold2, setLoadMoreThreshold = React.useState(function()
		return loadMoreThreshold or v.calculateLoadMoreThreshold(x)
	end)

	local itemWidth, setItemWidth = React.useState(function()
		if flag then
			return calculateItemWidth(numColumns2, columnGap2, sideMargin2, x, fractionalItemAmount2)
		end
		return 1
	end)

	local callback = React.useCallback(
		function(current: Vector2)
			local x = current.X

			local x2
			if defineFastFlag then
				x2 = Display.GetDisplayStore(false).getViewportSize(false)
					and Display.GetDisplayStore(false).getViewportSize(false).X
					or 0
			else
				x2 = store:getState().ScreenSize and store:getState().ScreenSize.X or 0
			end

			local v2 = sideMargin or v.calculateSideMargin(x, tokens, x2)
			setSideMargin(v2)

			local v3 = columnGap or v.calculateColumnGap(x, tokens, x2)
			setColumnGap(v3)

			local v4 = numColumns or v.calculateNumColumns(x, v2, v3, p, tokens)
			setNumColumns(v4)

			local v5 = fractionalItemAmount or v.calculateFractionalItemAmount(p, preferredInput)
			setFractionalItemAmount(v5)

			setLoadMoreThreshold(loadMoreThreshold or v.calculateLoadMoreThreshold(x))

			ref.current = current
			if flag then
				local itemWidth = calculateItemWidth(v4, v3, v2, x, v5)
				setItemWidth(itemWidth)
			end
		end,
		{
			p,
			flag,
			columnGap,
			sideMargin,
			numColumns,
			fractionalItemAmount,
			loadMoreThreshold,
			tokens,
			store,
		}
	)

	React.useEffect(function()
		local absoluteSizeChangedConnection
		if instance then
			callback(instance.AbsoluteSize)
			absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				callback(instance.AbsoluteSize)
			end)
		end
		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { callback, instance })

	return {
		numColumns = numColumns2,
		fractionalItemAmount = fractionalItemAmount2,
		columnGap = columnGap2,
		sideMargin = sideMargin2,
		verticalPadding = verticalPadding2,
		maxTilesToShow = maxTilesToShow,
		itemWidth = itemWidth,
		loadMoreThreshold = loadMoreThreshold2,
	}
end

return useCollectionLayoutParams