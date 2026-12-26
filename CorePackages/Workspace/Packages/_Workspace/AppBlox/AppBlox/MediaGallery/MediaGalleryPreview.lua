local RunService = game:GetService("RunService")
local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local EventConnection = require(parent.ReactUtils).EventConnection
local Otter = require(parent.Otter)
local Roact = require(parent.Roact)

local UIBlox = require(parent.UIBlox)
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local Images = UIBlox.App.ImageSet.Images
local getIconSize = UIBlox.App.ImageSet.getIconSize
local withStyle = UIBlox.Core.Style.withStyle

local t = require(parent.t)

local ThumbnailButton = require(script.Parent.ThumbnailButton)
local calcMediaGallerySizesFromHeight = require(script.Parent.calcMediaGallerySizesFromHeight)
local calcMediaGallerySizesFromWidth = require(script.Parent.calcMediaGallerySizesFromWidth)
local getShowItems = require(script.Parent.getShowItems)

local iconSize = getIconSize(IconSize.Medium)

local options = {
	frequency = 4,
	dampingRatio = 1,
}

local MediaGalleryPreview = Roact.Component:extend("MediaGalleryPreview")

MediaGalleryPreview.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.integer),

	size = t.optional(t.UDim2),

	fullWidth = t.optional(t.boolean),

	anchorPoint = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	items = t.array(t.strictInterface({
		imageId = t.string,

		isYouTubeVideo = t.optional(t.boolean),
	})),

	numberOfThumbnails = t.optional(t.integer),

	onPreviewActivated = t.optional(t.callback),

	onThumbnailActivated = t.optional(t.callback),

	onVideoPlayActivated = t.optional(t.callback),
})

MediaGalleryPreview.defaultProps = {
	size = UDim2.fromScale(1, 1),
	numberOfThumbnails = 5,
	fullWidth = false,
}

function MediaGalleryPreview.getDerivedStateFromProps(props, p)
	if p.items == props.items and p.numberOfThumbnails == props.numberOfThumbnails then
		return
	end

	local showItems, youTubeVideoItemsSize, imageItemsSize = getShowItems(props)
	return {
		items = props.items,
		numberOfThumbnails = props.numberOfThumbnails,
		itemsToShow = showItems,
		youTubeVideoItemsSize = youTubeVideoItemsSize,
		imageItemsSize = imageItemsSize,
		animationOn = imageItemsSize > 1,
		animatedIndex = youTubeVideoItemsSize + 1,
		selectedIndex = youTubeVideoItemsSize + 1,
	}
end

function MediaGalleryPreview:init()
	self.state = {
		items = nil,
		numberOfThumbnails = 1,
		itemsToShow = nil,
		youTubeVideoItemsSize = 0,
		imageItemsSize = 0,
		animationOn = false,
		animatedIndex = 1,
		selectedIndex = 1,
		showArrows = false,
		focusIndex = 1,
	}

	self.animationTime = 0
	self.scrolling = false
	self.scrollMotor = Otter.createSingleMotor(0)

	self.contentSize, self.updateContentSize = Roact.createBinding(UDim2.fromScale(1, 1))
	self.previewSize, self.updatePreviewSize = Roact.createBinding(UDim2.fromScale(1, 0.5))
	self.paginationSize, self.updatePaginationSize = Roact.createBinding(UDim2.fromScale(1, 0.5))
	self.thumbnailSize, self.updateThumbnailSize = Roact.createBinding(UDim2.fromScale(0, 0))

	self.canvasPosition, self.updateCanvasPosition = Roact.createBinding(Vector2.new(0, 0))
	self.progress, self.updateProgress = Roact.createBinding(0)
	self.previewTransparency, self.updatePreviewTransparency = Roact.createBinding(0)

	function self.onResize(guiObject)
		self:updateSizes(guiObject)
		self.updateCanvasPosition(Vector2.new(self:getCanvasPositionX(), 0))
	end

	function self.onMouseLeave(_, input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		self.resetAnimation()
		self:setState(function(p)
			local selectedIndex = p.selectedIndex
			local nextFocusIndex = self.getNextFocusIndex(selectedIndex)

			return {
				animationOn = p.imageItemsSize > 1,
				animatedIndex = selectedIndex,
				focusIndex = nextFocusIndex,
			}
		end)
	end

	function self.onPreviewActivated()
		self.resetAnimation()
		self:setState({ animationOn = false })

		if self.props.onPreviewActivated then
			local itemsToShow = self.state.itemsToShow
			local selectedIndex = self.state.selectedIndex
			local originalIndex = itemsToShow[selectedIndex].originalIndex

			self.props.onPreviewActivated(originalIndex)
		end
	end

	function self.onMouseEnterPagination(_, input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		self:setState(function(p)
			if p.showArrows then
				return
			end

			return { showArrows = true }
		end)
	end

	function self.onMouseLeavePagination(_, input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		self:setState(function(p)
			if not p.showArrows then
				return
			end

			return { showArrows = false }
		end)
	end

	function self.onCycleLeftActivated()
		if self.scrolling then
			return
		end

		local focusIndex = math.max(self.state.focusIndex - 1, 1)

		self.resetAnimation()
		self:setState({
			animationOn = false,
			focusIndex = focusIndex,
		})
	end

	function self.onCycleRightActivated()
		if self.scrolling then
			return
		end

		local len = #self.props.items
		local focusIndex = math.min(self.state.focusIndex + 1, len)

		self.resetAnimation()
		self:setState({
			animationOn = false,
			focusIndex = focusIndex,
		})
	end

	function self.onItemActivated(key)
		local itemsToShow = self.state.itemsToShow
		local isYouTubeVideo = itemsToShow[key].isYouTubeVideo
		local selectedIndex = self.state.selectedIndex

		self.resetAnimation()
		self:setState({
			animationOn = false,
			selectedIndex = not isYouTubeVideo and key or nil,
		})

		if isYouTubeVideo then
			self.onVideoPlayActivated(key)
		end

		if self.props.onThumbnailActivated then
			self.props.onThumbnailActivated(selectedIndex, key)
		end
	end

	function self.onItemPlayActivated(p)
		self.resetAnimation()
		self:setState({ animationOn = false })

		self.onVideoPlayActivated(p)
	end

	function self.onVideoPlayActivated(key)
		if self.props.onVideoPlayActivated then
			local itemsToShow = self.state.itemsToShow
			local originalIndex = itemsToShow[key].originalIndex

			self.props.onVideoPlayActivated(originalIndex)
		end
	end

	function self.getNextFocusIndex(p)
		local focusIndex = self.state.focusIndex
		local numberOfThumbnails = self.props.numberOfThumbnails

		if focusIndex > p then
			return p
		end

		if p >= focusIndex + numberOfThumbnails then
			return p - numberOfThumbnails + 1
		end

		return focusIndex
	end

	function self.resetAnimation()
		self.animationTime = 0
		self.updateProgress(0)
		self.updatePreviewTransparency(0)
	end

	function self.renderSteppedCallback(dt)
		self.animationTime += dt
		local v = self.animationTime - 4.5

		if self.animationTime > 5 then
			self.animationTime = 0
			self.updateProgress(0)

			local animatedIndex = self.state.animatedIndex
			local youTubeVideoItemsSize = self.state.youTubeVideoItemsSize
			local imageItemsSize = self.state.imageItemsSize
			local sum = (animatedIndex - youTubeVideoItemsSize) % imageItemsSize + 1 + youTubeVideoItemsSize

			local nextFocusIndex = self.getNextFocusIndex(sum)

			self:setState({
				animatedIndex = sum,
				selectedIndex = sum,
				focusIndex = nextFocusIndex,
			})
		else
			self.updateProgress(self.animationTime / 5)

			if v > 0 then
				self.updatePreviewTransparency(v / 0.5)
			end
		end
	end

	function self.scrollMotorOnStep(x)
		self.updateCanvasPosition(Vector2.new(x, 0))
	end

	function self.scrollMotorOnComplete()
		self.scrolling = false
	end

	self.scrollMotor:onStep(self.scrollMotorOnStep)
	self.scrollMotor:onComplete(self.scrollMotorOnComplete)
end

function MediaGalleryPreview:render()
	local layoutOrder = self.props.layoutOrder
	local anchorPoint = self.props.anchorPoint
	local position = self.props.position
	local size = self.props.size
	local numberOfThumbnails = self.props.numberOfThumbnails
	local len = #self.props.items

	local itemsToShow = self.state.itemsToShow
	local showArrows = self.state.showArrows
	local focusIndex = self.state.focusIndex
	local selectedIndex = self.state.selectedIndex
	local animationOn = self.state.animationOn
	local youTubeVideoItemsSize = self.state.youTubeVideoItemsSize
	local imageItemsSize = self.state.imageItemsSize

	local flag = len > 1 and not animationOn

	local key = animationOn and (selectedIndex - youTubeVideoItemsSize) % imageItemsSize + 1 + youTubeVideoItemsSize
		or nil

	local flag2 = numberOfThumbnails < len
	local isDisabled = focusIndex <= 1
	local isDisabled2 = focusIndex + numberOfThumbnails > #itemsToShow

	return withStyle(function(p)
		return Roact.createElement("Frame", {
			LayoutOrder = layoutOrder,
			Size = size,
			AnchorPoint = anchorPoint,
			Position = position,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			[Roact.Change.AbsoluteSize] = self.onResize,
			[Roact.Event.InputEnded] = flag and self.onMouseLeave or nil,
		}, {
			Content = Roact.createElement("Frame", {
				Size = self.contentSize,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, {
				ListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 24),
				}),
				Preview = Roact.createElement("Frame", {
					LayoutOrder = 1,
					Size = self.previewSize,
					BackgroundTransparency = 1,
				}, {
					AnimationLabel = animationOn and Roact.createElement("ImageLabel", {
						Size = UDim2.fromScale(1, 1),
						Image = key and itemsToShow[key].imageId,
						BackgroundTransparency = 1,
						ZIndex = -1,
					}, {
						Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
					}) or nil,
					Button = Roact.createElement("ImageButton", {
						Size = UDim2.fromScale(1, 1),
						Image = itemsToShow[selectedIndex].imageId,
						ImageTransparency = self.previewTransparency,
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						ZIndex = 1,
						[Roact.Event.Activated] = self.onPreviewActivated,
					}, {
						Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
					}),
				}),
				Pagination = Roact.createElement("Frame", {
					LayoutOrder = 2,
					Size = self.paginationSize,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					[Roact.Event.InputBegan] = flag2 and self.onMouseEnterPagination or nil,
					[Roact.Event.InputEnded] = flag2 and self.onMouseLeavePagination or nil,
				}, {
					LeftArrow = showArrows and Roact.createElement(IconButton, {
						size = UDim2.new(0, iconSize, 1, 0),
						anchorPoint = Vector2.new(0, 0.5),
						position = UDim2.fromScale(0, 0.5),
						icon = Images["icons/actions/cycleLeft"],
						isDisabled = isDisabled,
						onActivated = self.onCycleLeftActivated,
					}) or nil,
					Scroller = self:renderScroller(p),
					RightArrow = showArrows and Roact.createElement(IconButton, {
						size = UDim2.new(0, iconSize, 1, 0),
						anchorPoint = Vector2.new(1, 0.5),
						position = UDim2.fromScale(1, 0.5),
						icon = Images["icons/actions/cycleRight"],
						isDisabled = isDisabled2,
						onActivated = self.onCycleRightActivated,
					}) or nil,
				}),
			}),
			EventConnection = animationOn and Roact.createElement(EventConnection, {
				event = RunService.RenderStepped,
				callback = self.renderSteppedCallback,
			}) or nil,
		})
	end)
end

function MediaGalleryPreview:renderScroller(p)
	return Roact.createElement("ScrollingFrame", {
		Size = UDim2.new(1, -iconSize * 2, 1, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ClipsDescendants = true,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		CanvasPosition = self.canvasPosition,
		Selectable = false,
	}, self:renderThumbnails(p))
end

function MediaGalleryPreview:renderThumbnails(p)
	local selectedIndex = self.state.selectedIndex
	local animationOn = self.state.animationOn
	local animatedIndex = self.state.animatedIndex

	local children = {
		ListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 12),
		}),
	}

	for i, v in ipairs(self.state.itemsToShow) do
		local isSelected = i == selectedIndex
		local v2 = animationOn and i == animatedIndex
		local v3 = v.imageId and v.imageId ~= ""

		children["item" .. i] = Roact.createElement("Frame", {
			LayoutOrder = i,
			Size = self.thumbnailSize,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
		}, {
			Thumbnail = Roact.createElement(ThumbnailButton, {
				itemKey = i,
				imageId = v.imageId,
				isVideo = v.isYouTubeVideo,
				isSelected = isSelected,
				onActivated = v3 and self.onItemActivated or nil,
				onPlayActivated = v.isYouTubeVideo and self.onItemPlayActivated or nil,
				useScaledPlayButton = true,
			}),
			TimerBar = v2 and self:renderTimerBar(p) or nil,
		})
	end

	return children
end

function MediaGalleryPreview:renderTimerBar(p)
	local uiDefault = p.Theme.UIDefault
	local secondaryContent = p.Theme.SecondaryContent

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 100,
	}, {
		Background = Roact.createElement("Frame", {
			Size = self.thumbnailSize,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = uiDefault.Color,
			BackgroundTransparency = uiDefault.Transparency,
		}, {
			Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Progress = Roact.createElement("Frame", {
				Size = self.progress:map(function(xScale)
					return UDim2.fromScale(xScale, 1)
				end),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ClipsDescendants = true,
			}, {
				Foreground = Roact.createElement("Frame", {
					Size = self.thumbnailSize,
					BorderSizePixel = 0,
					BackgroundColor3 = secondaryContent.Color,
					BackgroundTransparency = secondaryContent.Transparency,
				}, {
					Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				}),
			}),
		}),
	})
end

function MediaGalleryPreview:didUpdate(_, p)
	if self.state.focusIndex ~= p.focusIndex then
		self:scrollToNewIndex()
	end

	if self.state.selectedIndex ~= p.selectedIndex then
		self.updatePreviewTransparency(0)
	end
end

function MediaGalleryPreview:updateSizes(guiObject)
	local x = guiObject.AbsoluteSize.X
	local y = guiObject.AbsoluteSize.Y
	local numberOfThumbnails = self.props.numberOfThumbnails

	local v = calcMediaGallerySizesFromWidth(x, numberOfThumbnails, self.props.fullWidth)
	if y < v.contentSize.Y.Offset then
		v = calcMediaGallerySizesFromHeight(y, numberOfThumbnails, self.props.fullWidth)
	end

	self.updateContentSize(v.contentSize)
	self.updatePreviewSize(v.previewSize)
	self.updatePaginationSize(v.paginationSize)
	self.updateThumbnailSize(v.thumbnailSize)
end

function MediaGalleryPreview:getCanvasPositionX()
	local focusIndex = self.state.focusIndex
	local offset = self.thumbnailSize:getValue().X.Offset
	return (focusIndex - 1) * (offset + 12)
end

function MediaGalleryPreview:scrollToNewIndex()
	local x = self.canvasPosition:getValue().X
	local canvasPositionX = self:getCanvasPositionX()

	self.scrollMotor:setGoal(Otter.instant(x))
	self.scrollMotor:setGoal(Otter.spring(canvasPositionX, options))
	self.scrolling = true
end

return MediaGalleryPreview