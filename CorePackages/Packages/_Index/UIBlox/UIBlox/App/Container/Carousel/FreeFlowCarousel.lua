local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local FitFrame = require(parent5.FitFrame)
local FitFrameOnAxis = FitFrame.FitFrameOnAxis
local isCallable = require(parent4.Utility.isCallable)

local CarouselHeader = require(parent.CarouselHeader)
local HorizontalCarousel = require(parent.HorizontalCarousel)

local FreeFlowCarousel = Roact.PureComponent:extend("FreeFlowCarousel")

FreeFlowCarousel.validateProps = t.strictInterface({
	identifier = t.optional(t.callback),

	headerText = t.optional(t.string),

	onSeeAll = t.optional(t.callback),

	itemList = t.array(t.any),

	renderItem = t.callback,

	itemSize = t.optional(t.Vector2),

	itemPadding = t.optional(t.number),

	carouselMargin = t.optional(t.number),

	innerPadding = t.optional(t.number),

	layoutOrder = t.optional(t.integer),

	loadNext = t.optional(t.callback),

	maxNumOfItemsVisible = t.optional(t.integer),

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

FreeFlowCarousel.defaultProps = {
	headerText = "",
	innerPadding = 12,
	itemPadding = 12,
	carouselMargin = 24,
}

function FreeFlowCarousel:render()
	local innerPadding = self.props.innerPadding
	local carouselMargin = self.props.carouselMargin

	return Roact.createElement(FitFrameOnAxis, {
		axis = FitFrameOnAxis.Axis.Vertical,
		minimumSize = UDim2.fromScale(1, 0),
		LayoutOrder = self.props.layoutOrder,
		contentPadding = UDim.new(0, innerPadding),
		BackgroundTransparency = 1,
	}, {
		CarouselHeader = Roact.createElement(CarouselHeader, {
			headerText = self.props.headerText,
			onSeeAll = self.props.onSeeAll,
			carouselMargin = carouselMargin,
			layoutOrder = 1,
		}),
		Carousel = Roact.createElement(HorizontalCarousel, {
			identifier = self.props.identifier,
			itemList = self.props.itemList,
			renderItem = self.props.renderItem,
			itemSize = self.props.itemSize,
			itemPadding = innerPadding,
			carouselMargin = carouselMargin,
			layoutOrder = 2,
			loadNext = self.props.loadNext,
			maxNumOfItemsVisible = self.props.maxNumOfItemsVisible,
			viewabilityConfigCallbackPairs = self.props.viewabilityConfigCallbackPairs,
		}),
	})
end

return FreeFlowCarousel