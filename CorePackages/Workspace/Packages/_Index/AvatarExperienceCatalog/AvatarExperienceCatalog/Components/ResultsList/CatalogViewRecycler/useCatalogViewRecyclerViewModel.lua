local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local AppCommonLib = require(parent.AppCommonLib)
local RecycledFeedTypes = require(parent.AvatarExperienceUIKit.RecycledFeedTypes)
local Constants = require(AvatarExperienceCatalog.Constants)

local CatalogViewRecyclerRows = require(script.Parent.CatalogViewRecyclerRows)
local CatalogViewRecyclerRowViews = require(script.Parent.CatalogViewRecyclerRowViews)
local CatalogViewRecyclerTypes = require(script.Parent.CatalogViewRecyclerTypes)

local overscan = game:DefineFastInt("AXCatalogViewRecyclerOverscan", 2)

local function useCatalogViewRecyclerViewModel(current)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(current)
	ref3.current = current

	local tokens = useTokens()
	local estimatedRowLength
	if current.itemHeight ~= nil then
		estimatedRowLength = current.itemHeight + tokens.Size.Size_400
	end

	local ref4 = React.useRef(nil)
	local catalogFeedItems = React.useMemo(function()
		return CatalogViewRecyclerRows.buildCatalogFeedItems(
			current.renderInfo,
			current.listHeaderComponent,
			current.listFooterComponent,
			ref4.current
		)
	end, { current.renderInfo, current.listHeaderComponent, current.listFooterComponent })
	React.useLayoutEffect(function()
		ref4.current = catalogFeedItems
	end, { catalogFeedItems })

	local ref5 = React.useRef(nil)
	local callback = React.useCallback(function()
		if ref5.current then
			ref5.current:Disconnect()
			ref5.current = nil
		end
	end, {})

	local scrollingFrameRef = React.useCallback(function(current)
		callback()
		ref2.current = current
		if current ~= nil then
			ref5.current = current:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				local onScroll = ref3.current.onScroll
				if onScroll then
					onScroll(current.CanvasPosition.Y)
				end
			end)

			local onScrollingFrameChanged = ref3.current.onScrollingFrameChanged
			if onScrollingFrameChanged then
				onScrollingFrameChanged(current)
			end
		end
	end, { callback })
	React.useEffect(function()
		return callback
	end, { callback })

	React.useImperativeHandle(current.flatListRef, function()
		return {
			scrollToOffset = function(_, node)
				local current = ref.current

				if current then
					current.scrollToOffset(node.offset or 0, node.animated)
				end
			end,
			getNativeScrollRef = function(_)
				return { _nativeRef = ref2 }
			end,
			captureScrollAnchorSnapshot = function(_)
				local current = ref.current
				return if current then current.captureScrollAnchorSnapshot() else nil
			end,
			restoreScrollAnchorSnapshot = function(_, p)
				local current = ref.current
				return if current then current.restoreScrollAnchorSnapshot(p) else false
			end,
		}
	end, {})

	return {
		items = catalogFeedItems.items,
		rowViews = CatalogViewRecyclerRowViews.rowViews,
		estimatedRowLength = estimatedRowLength,
		propagateEstimates = false,

		overscan = overscan,
		hideUntilMeasured = false,
		clipsDescendants = false,

		onEndReached = current.onEndReached,
		endReachedThreshold = current.onEndReachedThreshold,
		requestImpressionsSignal = current.requestImpressionsSignal,
		clearRemovedRows = true,

		scrollingFrameRef = scrollingFrameRef,
		feedRef = ref,
		scrollingFrameName = Constants.CATALOG_SCROLLING_FRAME_NAME,
		scrollingEnabled = current.scrollingEnabled,
		tag = "data-testid=catalog-view-recycler",
	}
end

return useCatalogViewRecyclerViewModel