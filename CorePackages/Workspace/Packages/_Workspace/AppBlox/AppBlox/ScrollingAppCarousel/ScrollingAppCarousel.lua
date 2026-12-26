local UserGameSettings = UserSettings():GetService("UserGameSettings")
local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local Otter = require(parent.Otter)
local Cryo = require(parent.Cryo)
local t = require(parent.t)
local ArgCheck = require(parent.ArgCheck)

local AppCarousel = require(script.Parent.AppCarousel)
local ScrollButton = require(script.Parent.ScrollButton)
local Images = UIBlox.App.ImageSet.Images

local defineFastFlag = game:DefineFastFlag("AXFixScrollingCarouselShowRightButton", false)

local iconsactionscycleLeft = Images["icons/actions/cycleLeft"]
local iconsactionscycleRight = Images["icons/actions/cycleRight"]

local options = {
	frequency = 2,
	dampingRatio = 0.9,
	restingPositionLimit = 0.5,
	restingVelocityLimit = 0.1,
}

local ScrollingAppCarousel = Roact.PureComponent:extend("ScrollingAppCarousel")

ScrollingAppCarousel.defaultProps = { carouselMargin = 0 }

ScrollingAppCarousel.validateProps = t.strictInterface({
	items = t.table,

	index = t.numberMin(1),

	itemCount = t.number,

	itemWidth = t.numberMin(1),

	itemPadding = t.number,

	carouselMargin = t.number,

	carouselHeight = t.number,

	canvasWidth = t.number,

	styleProps = t.optional(t.table),

	isScrollingDisabled = t.optional(t.boolean),

	onChangeCanvasPosition = t.callback,

	onRefCallback = t.optional(t.callback),

	shouldExpandToFitContentHeight = t.optional(t.boolean),
})

function ScrollingAppCarousel:getScrollState(itemPadding, carouselWidth)
	local sum = self + itemPadding
	return {
		maxNumOfItemsVisible = math.floor((carouselWidth + itemPadding) / sum),
	}
end

function ScrollingAppCarousel:handleMouseEvent(input, hoveringCarousel)
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		self:setState({ hoveringCarousel = hoveringCarousel })
	end
end

function ScrollingAppCarousel:handleScroll(flag)
	if self.state.animationActive then
		return
	end

	local index = self.props.index
	local maxNumOfItemsVisible = self.state.maxNumOfItemsVisible
	local sum = index + (flag and maxNumOfItemsVisible or -maxNumOfItemsVisible)
	self:scrollToIndex(index, sum)
end

function ScrollingAppCarousel:handleResize(guiObject)
	if self._isMounted then
		local carouselMargin = self.props.carouselMargin
		local carouselWidth = guiObject.AbsoluteSize.X - 2 * carouselMargin
		self:setState(Cryo.Dictionary.join({
			absoluteWidth = guiObject.AbsoluteSize.X,
			carouselWidth = carouselWidth,
		}, self.getScrollState(self.props.itemWidth, self.props.itemPadding, carouselWidth)))
	end
end

function ScrollingAppCarousel:scrollToIndex(index, p: number)
	ArgCheck.assert(not self.props.isScrollingDisabled, "scrolling should be disabled")

	local itemCount = self.props.itemCount
	local sum = self.props.itemWidth + self.props.itemPadding
	local maxNumOfItemsVisible = self.state.maxNumOfItemsVisible

	p = math.min(p, itemCount - maxNumOfItemsVisible + 1)
	p = math.max(p, 1)

	local product = (index - 1) * sum
	local product2 = (p - 1) * sum

	self:destroyMotor()
	self:createMotor(product)
	if UserGameSettings.ReducedMotion then
		self.carouselMotor:setGoal(Otter.instant(product2))
	else
		self.carouselMotor:setGoal(Otter.spring(product2, options))
	end
end

function ScrollingAppCarousel:createMotor(p)
	self.carouselMotor = Otter.createSingleMotor(p)
	self.carouselMotor:onStep(function(x)
		self:setState({
			animationActive = true,
			canvasPosition = Vector2.new(x, 0),
		})
	end)
	self.carouselMotor:onComplete(function()
		self:destroyMotor()
		self:setState({ animationActive = false })
	end)
end

function ScrollingAppCarousel:destroyMotor()
	if self.carouselMotor then
		self.carouselMotor:destroy()
		self.carouselMotor = nil
	end
end

function ScrollingAppCarousel:init()
	self:setState({
		carouselWidth = 0,
		hoveringCarousel = false,
		animationActive = false,
		canvasPosition = Vector2.new(0, 0),
		maxNumOfItemsVisible = 0,
		absoluteWidth = 0,
	})

	self.carouselMotor = nil

	function self.onMouseEnter(_, p)
		if self._isMounted then
			self:handleMouseEvent(p, true)
		end
	end

	function self.onMouseLeave(_, p)
		if self._isMounted then
			self:handleMouseEvent(p, false)
		end
	end

	self.frameRef = Roact.createRef()

	function self.onResize(guiObject)
		if self._isMounted then
			self:handleResize(guiObject)
			if self.props.onResize then
				self.props.onResize(guiObject)
			end
		end
	end

	function self.scrollLeft()
		if self._isMounted then
			self:handleScroll(false)
		end
	end

	function self.scrollRight()
		if self._isMounted then
			self:handleScroll(true)
		end
	end
end

function ScrollingAppCarousel.getDerivedStateFromProps(data, p)
	local carouselWidth = math.max(0, p.absoluteWidth - 2 * data.carouselMargin)
	return Cryo.Dictionary.join(
		{ carouselWidth = carouselWidth },
		ScrollingAppCarousel.getScrollState(data.itemWidth, data.itemPadding, carouselWidth)
	)
end

function ScrollingAppCarousel:didMount()
	self._isMounted = true
	local value = self.frameRef:getValue()
	self:handleResize(value)
end

function ScrollingAppCarousel:didUpdate(data, p)
	local flag = self.props.itemCount < data.itemCount
	local flag2 = self.props.itemWidth ~= data.itemWidth
	local flag3 = self.props.itemPadding ~= data.itemPadding
	local flag4 = self.state.maxNumOfItemsVisible ~= p.maxNumOfItemsVisible
	local v = not self.props.isScrollingDisabled and (flag or flag2 or flag3 or flag4)

	if v then
		self:scrollToIndex(self.props.index, data.index)
	end
end

function ScrollingAppCarousel:willUnmount()
	self._isMounted = false
	self:destroyMotor()
end

function ScrollingAppCarousel:render()
	local carouselMargin = self.props.carouselMargin
	local carouselHeight = self.props.carouselHeight

	local scrollLeftButton
	local scrollRightButton

	if self.state.hoveringCarousel then
		local isScrollingDisabled = self.props.isScrollingDisabled
		local flag = self.props.index > 1 and not isScrollingDisabled

		local v
		if defineFastFlag then
			v = self.props.index + self.state.maxNumOfItemsVisible < self.props.itemCount and not isScrollingDisabled
		else
			v = self.props.index + self.state.maxNumOfItemsVisible < self.props.itemCount
		end

		if flag then
			scrollLeftButton = Roact.createElement(ScrollButton, {
				icon = iconsactionscycleLeft,
				callback = self.scrollLeft,
			})
		end

		if v then
			scrollRightButton = Roact.createElement(ScrollButton, {
				icon = iconsactionscycleRight,
				callback = self.scrollRight,
			})
		end
	end

	local udim
	if self.props.styleProps and self.props.styleProps.leftPosition then
		udim = UDim2.new(0, self.props.styleProps.leftPosition, 0, 0)
	else
		udim = UDim2.fromScale(0, 0)
	end

	local udim_2
	if self.props.styleProps and self.props.styleProps.rightPosition then
		udim_2 = UDim2.new(1, self.props.styleProps.rightPosition, 0, 0)
	else
		udim_2 = UDim2.fromScale(1, 0)
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, carouselMargin, 0, carouselHeight),
		AutomaticSize = if self.props.shouldExpandToFitContentHeight then Enum.AutomaticSize.Y else nil,
		Position = UDim2.fromOffset(-carouselMargin, 0),
		BackgroundTransparency = 1,
		[Roact.Event.InputBegan] = self.onMouseEnter,
		[Roact.Event.InputEnded] = self.onMouseLeave,
		[Roact.Change.AbsoluteSize] = self.onResize,
		[Roact.Ref] = self.frameRef,
	}, {
		LeftMargin = Roact.createElement("Frame", {
			Position = udim,
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.new(0, carouselMargin, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, { ScrollLeftButton = scrollLeftButton }),
		Carousel = Roact.createElement("Frame", {
			Size = UDim2.new(1, -2 * carouselMargin, 1, 0),
			AutomaticSize = if self.props.shouldExpandToFitContentHeight then Enum.AutomaticSize.Y else nil,
			Position = UDim2.fromOffset(carouselMargin, 0),
			BackgroundTransparency = 1,
		}, {
			InnerCarouselContent = Roact.createElement(AppCarousel, {
				carouselHeight = carouselHeight,
				canvasWidth = self.props.canvasWidth,
				items = self.props.items,
				onChangeCanvasPosition = self.props.onChangeCanvasPosition,
				onRefCallback = self.props.onRefCallback,
				canvasPosition = self.state.canvasPosition,
				scrollingAnimationActive = if self.props.isScrollingDisabled then true else self.state.animationActive,
				shouldExpandToFitContentHeight = self.props.shouldExpandToFitContentHeight,
			}),
		}),
		RightMargin = Roact.createElement("Frame", {
			Position = udim_2,
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.new(0, carouselMargin, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, { ScrollRightButton = scrollRightButton }),
	})
end

return ScrollingAppCarousel