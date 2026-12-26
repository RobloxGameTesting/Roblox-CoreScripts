local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent
local Package = script.Parent.Parent
local packageParent = Package.Parent
local parent2 = packageParent.Parent

local Cryo = require(parent2.Cryo)
local Otter = require(parent2.Otter)
local Roact = require(parent2.Roact)
local t = require(parent2.t)
local RoactGamepad = require(parent2.RoactGamepad)

local Focusable = RoactGamepad.Focusable

local withStyle = require(parent2.UIBlox.Core.Style.withStyle)
local useCursorByType = require(Package.SelectionCursor.useCursorByType)
local CursorType = require(Package.SelectionCursor.CursorType)

local Images = require(parent2.UIBlox.App.ImageSet.Images)
local ScrollBarType = require(parent.Enum.ScrollBarType)
local ScrollBar = require(script.Parent.ScrollBar)

local options = {
	frequency = 3,
	dampingRatio = 1.5,
}

local VerticalScrollView = Roact.Component:extend("VerticalScrollView")

VerticalScrollView.validateProps = t.strictInterface({
	size = t.optional(t.UDim2),

	position = t.optional(t.UDim2),
	layoutOrder = t.optional(t.number),

	elasticBehavior = t.optional(t.EnumItem),
	canvasSizeY = t.optional(t.UDim),
	automaticSize = t.optional(t.enum(Enum.AutomaticSize)),

	useAutomaticCanvasSize = t.optional(t.boolean),

	isGamepadFocusable = t.optional(t.boolean),

	scrollingEnabled = t.optional(t.boolean),

	selectable = t.optional(t.boolean),

	[Roact.Change.CanvasPosition] = t.optional(t.callback),
	[Roact.Change.CanvasSize] = t.optional(t.callback),
	scrollingFrameRef = t.optional(t.table),

	NextSelectionLeft = t.optional(t.table),

	NextSelectionRight = t.optional(t.table),

	NextSelectionUp = t.optional(t.table),

	NextSelectionDown = t.optional(t.table),

	[Roact.Children] = t.optional(t.table),

	scrollBarType = t.optional(t.string),

	cursor = t.table,
})

VerticalScrollView.defaultProps = {
	size = UDim2.new(1, 0, 1, 0),
	canvasSizeY = UDim.new(2, 0),
	automaticSize = Enum.AutomaticSize.None,
	useAutomaticCanvasSize = false,
	isGamepadFocusable = false,
	selectable = nil,
	scrollingEnabled = true,
	scrollBarType = ScrollBarType.Compact,
}

function VerticalScrollView:init()
	self.parentFrameRef = Roact.createRef()
	self.mainCanvasRef = Roact.createRef()

	self.scrollPosition, self.updateScroll = Roact.createBinding(0)
	self.mainCanvasSize, self.updateCanvasSize = Roact.createBinding(Vector2.new(0, 0))

	self:setState({ scrollingWithTouch = false })

	self.scrollBarImageTransparency, self.updateScrollBarImageTransparency = Roact.createBinding(1)
	self.scrollBarImageTransparencyMotor = Otter.createSingleMotor(0)
	self.scrollBarImageTransparencyMotor:onStep(self.updateScrollBarImageTransparency)

	self.lastTimeCanvasPositionChanged = tick()

	self.waitToHideSidebarConnection = nil
	function self.waitToHideSidebar()
		local now = tick()
		local elapsed = now - self.lastTimeCanvasPositionChanged
		if elapsed > 0.7 then
			self.scrollBarImageTransparencyMotor:setGoal(Otter.spring(1, options))
			self.disconnectWaitToHideSidebar()
		end
	end
	function self.disconnectWaitToHideSidebar()
		if self.waitToHideSidebarConnection then
			self.waitToHideSidebarConnection:Disconnect()
			self.waitToHideSidebarConnection = nil
		end
	end
	function self.inputBegan(_, input)
		if not self.props.scrollingEnabled then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self.disconnectWaitToHideSidebar()
			self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(0))
		end
	end
	function self.inputEnded(_, input)
		if not self.props.scrollingEnabled then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self.disconnectWaitToHideSidebar()
			self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(1))
		end
	end
	function self.canvasPosition(scrollingFrame)
		self.lastTimeCanvasPositionChanged = tick()
		if not self.waitToHideSidebarConnection and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(0))
			self.waitToHideSidebarConnection = RunService.Heartbeat:Connect(self.waitToHideSidebar)
		end

		self.updateScroll(scrollingFrame.CanvasPosition.Y)

		if self.props[Roact.Change.CanvasPosition] then
			self.props[Roact.Change.CanvasPosition](scrollingFrame)
		end
	end

	function self.onGamepadFocused()
		self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(0))
	end

	function self.onGamepadFocusLost()
		self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(1))
	end

	function self.getMainCanvasPosition()
		return self.scrollPosition:map(function(y)
			return Vector2.new(0, y)
		end)
	end

	function self.onMainCanvasSizeChange(scrollingFrame)
		self.updateCanvasSize(scrollingFrame.AbsoluteCanvasSize)
	end

	function self.getMainCanvasSize()
		return self.mainCanvasSize:map(function(value)
			return UDim2.new(0, 2, 0, value.Y)
		end)
	end

	self.viewSize, self.updateViewSize = Roact.createBinding(Vector2.new(0, 0))
	self.mainCanvasPosition, self.updateMainCanvasPosition = Roact.createBinding(Vector2.new(0, 0))

	function self.onScrollBarDragging(y)
		self.updateMainCanvasPosition(Vector2.new(0, y))
	end

	function self.onViewSizeChange(guiObject)
		self.updateViewSize(guiObject.AbsoluteSize)
	end

	function self.onSelectionChanged(ancestor, flag, _, instance)
		if not flag and instance == nil then
			self.onGamepadFocusLost()
			return
		end

		if flag or instance:IsDescendantOf(ancestor) then
			self.onGamepadFocused()
		else
			self.onGamepadFocusLost()
		end
	end
end

function VerticalScrollView:getScrollBarStyleProps(p, scrollBarType)
	local tokens = p.Tokens

	if scrollBarType == ScrollBarType.Wide then
		return {
			userInteractionEnabled = true,
			width = tokens.Size.Size_400,
			handleWidth = tokens.Size.Size_200,
			paddingStartEnd = tokens.Size.Size_100,
			marginRight = 0,
		}
	elseif scrollBarType == ScrollBarType.Gamepad then
		return {
			userInteractionEnabled = false,
			width = tokens.Size.Size_400,
			handleWidth = tokens.Size.Size_200,
			handleIcon = Images["icons/controls/keys/xboxRSVertical"],
			handleIconSize = tokens.Size.Size_900,
			handleIconColor = {
				Color = tokens.Color.Content.Emphasis.Color3,
				Transparency = tokens.Color.Content.Emphasis.Transparency,
			},
			paddingStartEnd = tokens.Size.Size_600,
			marginRight = tokens.Size.Size_600,
		}
	end

	return {
		userInteractionEnabled = false,
		width = tokens.Size.Size_300,
		handleWidth = tokens.Size.Size_50,
		paddingStartEnd = tokens.Size.Size_100,
		marginRight = 0,
	}
end

function VerticalScrollView:renderScrollBar(p)
	local tokens = p.Tokens
	local scrollBarType = self.props.scrollBarType

	local scrollBarStyleProps = self:getScrollBarStyleProps(p, scrollBarType)

	return Roact.createElement(ScrollBar, {
		userInteractionEnabled = scrollBarStyleProps.userInteractionEnabled,
		width = scrollBarStyleProps.width,
		anchorPoint = Vector2.new(1, 0),
		position = UDim2.new(1, -scrollBarStyleProps.marginRight, 0, 0),
		zIndex = 2,
		transparency = self.scrollBarImageTransparency,
		backgroundColor = scrollBarStyleProps.backgroundColor,
		paddingStartEnd = scrollBarStyleProps.paddingStartEnd,
		handleWidth = scrollBarStyleProps.handleWidth,
		handleColor = {
			Color = tokens.Color.Shift.Shift_400.Color3,
			Transparency = tokens.Color.Shift.Shift_400.Transparency,
		},
		handleCornerRadius = tokens.Radius.Circle,
		handleIcon = scrollBarStyleProps.handleIcon,
		handleIconColor = scrollBarStyleProps.handleIconColor,
		handleIconSize = scrollBarStyleProps.handleIconSize,
		onDragging = self.onScrollBarDragging,

		viewSize = self.viewSize,
		canvasSize = self.mainCanvasSize,
		canvasPosition = self.getMainCanvasPosition(),
	})
end

function VerticalScrollView:renderWithProviders(p, _, selectionImageObject)
	local position = self.props.position
	local size = self.props.size
	local layoutOrder = self.props.layoutOrder
	local canvasSizeY = self.props.canvasSizeY
	local automaticSize = self.props.automaticSize
	local y = self.props.useAutomaticCanvasSize and Enum.AutomaticSize.Y or nil
	local isGamepadFocusable = self.props.isGamepadFocusable
	local scrollingEnabled = self.props.scrollingEnabled

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		AutomaticSize = automaticSize,
		LayoutOrder = layoutOrder,
		ClipsDescendants = true,

		[Roact.Ref] = self.parentFrameRef,
	}, {
		MainCanvas = Roact.createElement(isGamepadFocusable and Focusable.ScrollingFrame or "ScrollingFrame", {
			Active = false,
			AutomaticSize = automaticSize,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ElasticBehavior = self.props.elasticBehavior,

			CanvasSize = UDim2.new(UDim.new(1, 0), canvasSizeY),
			AutomaticCanvasSize = y,
			CanvasPosition = self.mainCanvasPosition,

			ScrollingEnabled = scrollingEnabled,
			ScrollingDirection = Enum.ScrollingDirection.Y,

			ScrollBarImageTransparency = 1,
			ScrollBarThickness = 0,

			Selectable = self.props.selectable,
			SelectionImageObject = selectionImageObject,
			onFocusGained = isGamepadFocusable and self.onGamepadFocused or nil,
			onFocusLost = isGamepadFocusable and self.onGamepadFocusLost or nil,

			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,

			[Roact.Event.InputBegan] = self.inputBegan,
			[Roact.Event.InputEnded] = self.inputEnded,
			[Roact.Change.CanvasPosition] = self.canvasPosition,
			[Roact.Change.AbsoluteCanvasSize] = self.onMainCanvasSizeChange,
			[Roact.Change.CanvasSize] = self.props[Roact.Change.CanvasSize],

			[Roact.Ref] = self.props.scrollingFrameRef,

			[Roact.Change.AbsoluteSize] = self.onViewSizeChange,
			[Roact.Event.SelectionChanged] = if isGamepadFocusable then self.onSelectionChanged else nil,
		}, self.props[Roact.Children]),

		ScrollBar = self:renderScrollBar(p),
	})
end

function VerticalScrollView:render()
	return withStyle(function(p)
		return self:renderWithProviders(p, nil, self.props.cursor)
	end)
end

function VerticalScrollView:willUnmount()
	self.disconnectWaitToHideSidebar()
end

return Roact.forwardRef(function(p, scrollingFrameRef)
	local cursor = useCursorByType(CursorType.RoundedRect)
	return Roact.createElement(
		VerticalScrollView,
		Cryo.Dictionary.join(p, { scrollingFrameRef = scrollingFrameRef, cursor = cursor })
	)
end)