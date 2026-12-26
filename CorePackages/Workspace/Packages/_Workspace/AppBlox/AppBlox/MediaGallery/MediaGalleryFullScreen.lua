local UserInputService = game:GetService("UserInputService")
local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local EventConnection = require(parent.ReactUtils).EventConnection
local Roact = require(parent.Roact)
local t = require(parent.t)

local UIBlox = require(parent.UIBlox)
local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images
local withStyle = UIBlox.Core.Style.withStyle

local ThumbnailButton = require(script.Parent.ThumbnailButton)
local getShowItems = require(script.Parent.getShowItems)

local MediaGalleryFullScreen = Roact.Component:extend("MediaGalleryFullScreen")

MediaGalleryFullScreen.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),

	size = t.optional(t.UDim2),

	anchorPoint = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	items = t.array(t.interface({
		imageId = t.string,

		isYouTubeVideo = t.optional(t.boolean),
	})),

	showIndex = t.optional(t.integer),

	onVideoPlayActivated = t.optional(t.callback),
})

MediaGalleryFullScreen.defaultProps = {
	size = UDim2.fromScale(1, 1),
	showIndex = 1,
}

function MediaGalleryFullScreen.getDerivedStateFromProps(props, data)
	local derivedState

	if data.items ~= props.items then
		local showItems = getShowItems(props)

		derivedState = {
			items = props.items,
			itemsToShow = showItems,
			showArrows = #showItems > 1,
			focusIndex = math.min(data.focusIndex or 1, #showItems),
		}
	end

	if data.showIndex ~= props.showIndex then
		derivedState = derivedState or {}
		derivedState.showIndex = props.showIndex
		derivedState.focusIndex = math.min(props.showIndex, #props.items)
	end

	return derivedState
end

function MediaGalleryFullScreen:init()
	self.state = {
		items = nil,
		itemsToShow = nil,
		showArrows = true,
		focusIndex = 1,
		showIndex = 1,
	}

	self.itemFrameSize, self.updateItemFrameSize = Roact.createBinding(UDim2.fromScale(1, 1))
	self.arrowButtonSize, self.updateArrowButtonSize = Roact.createBinding(UDim2.new(0, 96, 1, 0))
	self.leftArrowPosition, self.updateLeftArrowPosition = Roact.createBinding(UDim2.new(0.5, 0, 0.5, 0))
	self.rightArrowPosition, self.updateRightArrowPosition = Roact.createBinding(UDim2.new(0.5, 0, 0.5, 0))

	function self.onResize(guiObject)
		local x = guiObject.AbsoluteSize.X
		local yOffset = guiObject.AbsoluteSize.Y
		local xOffset = math.floor(yOffset * (16 / 9))
		if xOffset > x then
			xOffset = x
			yOffset = math.floor(xOffset / (16 / 9))
		end

		self.updateItemFrameSize(UDim2.new(0, xOffset, 0, yOffset))
	end

	function self.onImageResize(guiObject)
		local x = guiObject.AbsoluteSize.X
		local y = guiObject.AbsoluteSize.Y

		self.updateLeftArrowPosition(UDim2.new(0.5, -x / 2, 0.5, 0))
		self.updateRightArrowPosition(UDim2.new(0.5, x / 2, 0.5, 0))
		self.updateArrowButtonSize(UDim2.new(0, 96, 0, y))
	end

	function self.onUserInputBegan(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		local focusIndex = self.state.focusIndex
		local len = #self.props.items

		if input.KeyCode == Enum.KeyCode.Left and focusIndex > 1 then
			self.showPreviousItem()
		elseif input.KeyCode == Enum.KeyCode.Right and focusIndex < len then
			self.showNextItem()
		end
	end

	function self.showPreviousItem()
		local focusIndex = self.state.focusIndex - 1
		if focusIndex < 1 then
			focusIndex = 1
		end

		self:setState({ focusIndex = focusIndex })
	end

	function self.showNextItem()
		local len = #self.props.items
		local focusIndex = self.state.focusIndex + 1
		if focusIndex > len then
			focusIndex = len
		end

		self:setState({ focusIndex = focusIndex })
	end

	function self.cycleNext()
		local len = #self.props.items
		local focusIndex = self.state.focusIndex + 1
		if focusIndex > len then
			focusIndex = 1
		end

		self:setState({ focusIndex = focusIndex })
	end

	function self.onVideoPlayActivated(originalIndex)
		if self.props.onVideoPlayActivated then
			local itemsToShow = self.state.itemsToShow
			local originalIndex2 = itemsToShow[originalIndex].originalIndex

			self.props.onVideoPlayActivated(originalIndex2)
		end
	end
end
local function renderArrowButton(_, key, isDisabled, anchorPoint, position, size, onActivated)
	return Roact.createElement("Frame", {
		Size = size,
		AnchorPoint = anchorPoint,
		Position = position,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ZIndex = 100,
	}, {
		ArrowButton = Roact.createElement(IconButton, {
			size = UDim2.fromScale(1, 1),
			icon = Images[key],
			showBackground = true,
			backgroundTransparency = 1,
			isDisabled = isDisabled,
			onActivated = onActivated,
		}),
	})
end

function MediaGalleryFullScreen:render()
	return withStyle(function(p)
		return self:renderWithProvider(p)
	end)
end

function MediaGalleryFullScreen:renderWithProvider(p)
	local layoutOrder = self.props.layoutOrder
	local anchorPoint = self.props.anchorPoint
	local position = self.props.position
	local size = self.props.size

	local itemsToShow = self.state.itemsToShow
	local showArrows = self.state.showArrows
	local focusIndex = self.state.focusIndex

	local entry = itemsToShow[focusIndex]
	local isDisabled = focusIndex <= 1
	local isDisabled2 = focusIndex >= #itemsToShow

	return Roact.createElement("Frame", {
		LayoutOrder = layoutOrder,
		Size = size,
		AnchorPoint = anchorPoint,
		Position = position,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		[Roact.Change.AbsoluteSize] = self.onResize,
	}, {
		LeftArrow = if showArrows
			then renderArrowButton(
				p,
				"icons/actions/cycleLeft",
				isDisabled,
				Vector2.new(1, 0.5),
				self.leftArrowPosition,
				self.arrowButtonSize,
				self.showPreviousItem
			)
			else nil,

		FullScreenItemFrame = Roact.createElement("Frame", {
			Size = UDim2.new(1, -192, 1, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			[Roact.Change.AbsoluteSize] = self.onImageResize,
		}, {
			UIAspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", { AspectRatio = 16 / 9 }),
			Item = Roact.createElement(ThumbnailButton, {
				itemKey = focusIndex,
				imageId = entry.imageId,
				isVideo = entry.isYouTubeVideo,
				userInteractionEnabled = true,
				onActivated = self.cycleNext,
				onPlayActivated = entry.isYouTubeVideo and self.onVideoPlayActivated or nil,
			}),
		}),
		RightArrow = if showArrows
			then renderArrowButton(
				p,
				"icons/actions/cycleRight",
				isDisabled2,
				Vector2.new(0, 0.5),
				self.rightArrowPosition,
				self.arrowButtonSize,
				self.showNextItem
			)
			else nil,

		EventConnection = showArrows and Roact.createElement(EventConnection, {
			event = UserInputService.InputBegan,
			callback = self.onUserInputBegan,
		}) or nil,
	})
end

return MediaGalleryFullScreen