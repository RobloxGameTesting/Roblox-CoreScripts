local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local Images = require(parent3.ImageSet.Images)

local ScrollButton = require(parent.ScrollButton)

local isCallable = require(parent4.Utility.isCallable)

local VirtualizedList = require(parent5.VirtualizedList)
local BidirectionalFlatList = VirtualizedList.BidirectionalFlatList

local Promise = require(parent5.Promise)
local LuauPolyfill = require(parent5.LuauPolyfill)

local iconsactionscycleLeft = Images["icons/actions/cycleLeft"]
local iconsactionscycleRight = Images["icons/actions/cycleRight"]

local HorizontalCarousel = Roact.PureComponent:extend("HorizontalCarousel")

HorizontalCarousel.validateProps = t.strictInterface({
	itemList = t.array(t.any),

	renderItem = t.callback,

	identifier = t.optional(t.callback),

	itemSize = t.optional(t.Vector2),

	itemPadding = t.optional(t.number),

	carouselMargin = t.optional(t.number),

	layoutOrder = t.optional(t.integer),

	loadNext = t.optional(t.callback),

	loadPrevious = t.optional(t.callback),

	animateScrolling = t.optional(t.boolean),

	maxNumOfItemsVisible = t.optional(t.integer),

	onContentSizeChange = t.optional(t.callback),

	viewabilityConfigCallbackPairs = t.optional(t.array(t.strictInterface({
		viewabilityConfig = t.strictInterface({
			minimumViewTime = t.optional(t.number),
			viewAreaCoveragePercentThreshold = t.optional(t.number),
			itemVisiblePercentThreshold = t.optional(t.number),
			waitForInteraction = t.optional(t.boolean),
		}),
		onViewableItemsChanged = isCallable,
	}))),
})

HorizontalCarousel.defaultProps = {
	itemSize = Vector2.new(1, 1),
	itemPadding = 12,
	maxNumOfItemsVisible = 0,
}

local function updateScrollState(p: number?, maxNumOfItemsVisible: number, numOfItems: number?, _: number?)
	if p == nil then
		return {}
	end

	if numOfItems == nil or numOfItems == 0 then
		return {
			showLeftButton = false,
			showRightButton = false,
		}
	end

	local index = p
	local showLeftButton = true
	local showRightButton = true

	if index <= 1 then
		index = 1
		showLeftButton = false
	elseif index > numOfItems then
		index = numOfItems
		showRightButton = false
	end

	if numOfItems < index + maxNumOfItemsVisible then
		showRightButton = false
	end

	return {
		index = index,
		showLeftButton = showLeftButton,
		showRightButton = showRightButton,
		numOfItems = numOfItems,
	}
end

local function fn(callback) -- 2 equivalent calls inferred from this helper
	if not callback then
		return nil
	end
	return Promise.is(callback) and callback or Promise.promisify(callback)
end

function HorizontalCarousel.getDerivedStateFromProps(props, data)
	local numOfItems = #props.itemList
	if data.numOfItems ~= numOfItems then
		return updateScrollState(data.index, data.maxNumOfItemsVisible, numOfItems)
	end
	return nil
end

function HorizontalCarousel:init()
	self.frameRef = Roact.createRef()
	self.listRef = Roact.createRef()

	local v = { anchorIndex = 1 }

	self:setState({
		index = 1,
		hovering = false,
		showLeftButton = false,
		showRightButton = false,
		maxNumOfItemsVisible = self.props.maxNumOfItemsVisible,
		numOfItems = 0,
	})

	function self.onMouseEnter(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self:setState(function(p)
				local anchorIndex = v.anchorIndex
				return LuauPolyfill.Object.assign(
					updateScrollState(anchorIndex, p.maxNumOfItemsVisible, p.numOfItems),
					{ hovering = true }
				)
			end)
		end
	end

	function self.onMouseLeave(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self:setState({ hovering = false })
		end
	end

	function self.onResize(guiObject)
		local x = guiObject.AbsoluteSize.X
		self:setState(function(_, p)
			local maxNumOfItemsVisible = math.floor(x / (p.itemSize.X + p.itemPadding))
			return { maxNumOfItemsVisible = maxNumOfItemsVisible }
		end)
	end

	function self.onScrollUpdate(scrollingFrame)
		local x = self.props.itemSize.X + self.props.itemPadding
		local x2 = scrollingFrame.CanvasPosition.X > 0 and scrollingFrame.CanvasPosition.X or 0
		v = {
			anchorIndex = math.floor(x2 / x) + 1,
			animationActive = false,
		}
	end

	function self.scrollLeft()
		if v.animationActive then
			return
		end
		self:setState(function(p, p2)
			local difference = v.anchorIndex - p.maxNumOfItemsVisible
			if self.listRef then
				self.listRef.current:scrollToIndex({
					animated = true,
					index = difference > 1 and difference or 1,
					viewOffset = p2.itemSize.X + p2.itemPadding,
				})
			end
			return updateScrollState(difference, p.maxNumOfItemsVisible, p.numOfItems)
		end)
	end

	function self.scrollRight()
		if v.animationActive then
			return
		end
		self:setState(function(p, p2)
			local index = v.anchorIndex + p.maxNumOfItemsVisible
			if self.listRef then
				self.listRef.current:scrollToIndex({
					animated = true,
					index = index,
					viewOffset = p2.itemSize.X + p2.itemPadding,
				})
			end
			return updateScrollState(index, p.maxNumOfItemsVisible, p.numOfItems)
		end)
	end

	function self.proxyKeyExtractor(a, b)
		local props = self.props
		return if props.identifier then props.identifier(a, b) else nil
	end

	function self.proxyRenderItem(p)
		local props = self.props
		return props.renderItem(p.item)
	end

	function self.getItemLayout(list, index)
		local props = self.props
		local x = props.itemSize.X + (props.itemPadding or 0)
		local offset = x * (index - 1) + (props.carouselMargin or 0)
		local length = if index == #list then props.itemSize.X else x

		return {
			length = length,
			offset = offset,
			index = index,
		}
	end
end

function HorizontalCarousel:render()
	local props = self.props
	local state = self.state

	local itemList = props.itemList
	local itemSize = props.itemSize
	local itemPadding = props.itemPadding

	local carouselMargin = props.carouselMargin
	local layoutOrder = props.layoutOrder

	local loadNext = props.loadNext
	local loadPrevious = props.loadPrevious

	local scrollLeftButton
	if state.hovering and state.showLeftButton then
		scrollLeftButton = Roact.createElement(ScrollButton, {
			icon = iconsactionscycleLeft,
			callback = self.scrollLeft,
		})
	end

	local scrollRightButton
	if state.hovering and state.showRightButton then
		scrollRightButton = Roact.createElement(ScrollButton, {
			icon = iconsactionscycleRight,
			callback = self.scrollRight,
		})
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, itemSize.Y),
		LayoutOrder = layoutOrder,
		BackgroundTransparency = 1,
		[Roact.Ref] = self.frameRef,
		[Roact.Event.InputBegan] = self.onMouseEnter,
		[Roact.Event.InputEnded] = self.onMouseLeave,
		[Roact.Change.AbsoluteSize] = self.onResize,
	}, {
		LeftMargin = Roact.createElement("Frame", {
			Position = UDim2.fromScale(0, 0),
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.new(0, carouselMargin, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, { ScrollLeftButton = scrollLeftButton }),
		ScrollerCarousel = state.maxNumOfItemsVisible > 0 and Roact.createElement(BidirectionalFlatList, {
			[Roact.Ref] = self.listRef,

			data = itemList,
			renderItem = self.proxyRenderItem,
			keyExtractor = self.proxyKeyExtractor,

			horizontal = true,
			initialScrollIndex = 1,
			initialNumToRender = 10,
			windowSize = 5,

			onScroll = self.onScrollUpdate,

			onStartReachedThreshold = 1,
			onStartReached = fn(loadPrevious), -- inferred equivalent call
			onEndReachedThreshold = 1,
			onEndReached = fn(loadNext), -- inferred equivalent call

			overrideAutomaticCanvasSize = true,
			getItemLayout = self.getItemLayout,

			viewabilityConfigCallbackPairs = props.viewabilityConfigCallbackPairs,

			ItemSeparatorComponent = if itemPadding
				then function()
					return Roact.createFragment({
						ItemPadding = Roact.createElement("UIPadding", {
							PaddingRight = UDim.new(0, itemPadding),
						}),
					})
				end
				else nil,

			showDefaultLoadingIndicators = false,
			ListHeaderComponent = if carouselMargin
				then function()
					return Roact.createFragment({
						LeftCarouselMargin = Roact.createElement("Frame", {
							Position = UDim2.fromScale(0, 0),
							AnchorPoint = Vector2.new(0, 0),
							BackgroundTransparency = 1,
							Size = UDim2.new(0, carouselMargin, 1, 0),
						}),
					})
				end
				else nil,

			ListFooterComponent = if carouselMargin
				then function()
					return Roact.createFragment({
						RightCarouselMargin = Roact.createElement("Frame", {
							Position = UDim2.fromScale(0, 0),
							AnchorPoint = Vector2.new(0, 0),
							BackgroundTransparency = 1,
							Size = UDim2.new(0, carouselMargin, 1, 0),
						}),
					})
				end
				else nil,

			contentContainerStyle = {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0, 1),
				ClipsDescendants = false,
			},
			style = {
				BackgroundTransparency = 1,
				ScrollBarThickness = 0,
			},

			onContentSizeChange = props.onContentSizeChange,
		}) or nil,
		RightMargin = Roact.createElement("Frame", {
			Position = UDim2.fromScale(1, 0),
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.new(0, carouselMargin, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, { ScrollRightButton = scrollRightButton }),
	})
end

return HorizontalCarousel