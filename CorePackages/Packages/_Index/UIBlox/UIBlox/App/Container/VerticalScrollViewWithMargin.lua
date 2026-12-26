local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Package = script.Parent.Parent
local parent = Package.Parent
local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local Otter = require(parent2.Otter)
local Roact = require(parent2.Roact)
local t = require(parent2.t)
local RoactGamepad = require(parent2.RoactGamepad)

local Focusable = RoactGamepad.Focusable

local withStyle = require(parent2.UIBlox.Core.Style.withStyle)
local useCursorByType = require(Package.SelectionCursor.useCursorByType)
local CursorType = require(Package.SelectionCursor.CursorType)

local getPageMargin = require(parent.App.Container.getPageMargin)

local udim = UDim.new(0, 0)

local options = {
	frequency = 3,
	dampingRatio = 1.5,
}

local VerticalScrollView = Roact.Component:extend("VerticalScrollView")

VerticalScrollView.validateProps = t.strictInterface({
	size = t.optional(t.UDim2),

	position = t.optional(t.UDim2),

	elasticBehavior = t.optional(t.EnumItem),

	canvasSizeY = t.optional(t.UDim),

	useAutomaticCanvasSize = t.optional(t.boolean),

	paddingHorizontal = t.optional(t.number),

	paddingTop = t.optional(t.number),

	isGamepadFocusable = t.optional(t.boolean),

	Selectable = t.optional(t.boolean),

	[Roact.Change.CanvasPosition] = t.optional(t.callback),
	[Roact.Change.CanvasSize] = t.optional(t.callback),
	scrollingFrameRef = t.optional(t.table),

	onSelectionChanged = t.optional(t.callback),

	CanvasPosition = t.optional(t.union(t.table, t.Vector2)),

	ScrollingEnabled = t.optional(t.boolean),

	NextSelectionLeft = t.optional(t.table),

	NextSelectionRight = t.optional(t.table),

	NextSelectionUp = t.optional(t.table),

	NextSelectionDown = t.optional(t.table),

	cursor = t.table,

	[Roact.Children] = t.optional(t.table),
})

VerticalScrollView.defaultProps = {
	size = UDim2.new(1, 0, 1, 0),
	canvasSizeY = UDim.new(2, 0),
	useAutomaticCanvasSize = false,
	isGamepadFocusable = false,
	Selectable = true,
}

function VerticalScrollView:init()
	self:setState({
		scrollBarThickness = 0,
		scrollingWithTouch = false,
	})

	self.scrollBarImageTransparency, self.updateScrollBarImageTransparency = Roact.createBinding(0)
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
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self.disconnectWaitToHideSidebar()
			self:setState({ scrollBarThickness = 8 })
			self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(0))
		end
	end
	function self.inputEnded(_, input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self.disconnectWaitToHideSidebar()
			self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(1))
		end
	end
	function self.canvasPosition(p)
		self.lastTimeCanvasPositionChanged = tick()
		if not self.waitToHideSidebarConnection and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(0))
			self:setState({ scrollBarThickness = 2 })
			self.waitToHideSidebarConnection = RunService.Heartbeat:Connect(self.waitToHideSidebar)
		end

		if self.props[Roact.Change.CanvasPosition] then
			self.props[Roact.Change.CanvasPosition](p)
		end
	end

	function self.onGamepadFocused()
		self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(0))
		self:setState({ scrollBarThickness = 2 })
	end

	function self.onGamepadFocusLost()
		self.scrollBarImageTransparencyMotor:setGoal(Otter.instant(1))
	end

	self.parentFrameRef = Roact.createRef()
	self.paddingBinding, self.updatePaddingBinding = Roact.createBinding(0)

	function self.getPadding(value: number?)
		value = value or 0
		if self.props.paddingHorizontal then
			local offset = math.max(0, self.props.paddingHorizontal - value)
			return UDim.new(0, offset)
		end
		return self.paddingBinding:map(function(value2)
			return UDim.new(0, getPageMargin(value2) - value)
		end)
	end
end

function VerticalScrollView:renderWithProviders(p, _, selectionImageObject)
	local theme = p.Theme

	local canvasSizeY = self.props.canvasSizeY
	local v = self.props[Roact.Children] or {}
	local position = self.props.position
	local size = self.props.size

	local isGamepadFocusable = self.props.isGamepadFocusable

	local scrollBarThickness = self.state.scrollBarThickness

	local joined = Cryo.Dictionary.join({
		scrollingFrameInnerMargin = Roact.createElement("UIPadding", {
			PaddingTop = if self.props.paddingTop ~= nil then UDim.new(0, self.props.paddingTop) else nil,
			PaddingLeft = self.getPadding(),
			PaddingRight = self.getPadding(4),
		}),
	}, v)

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		[Roact.Change.AbsoluteSize] = function(guiObject)
			self.updatePaddingBinding(guiObject.AbsoluteSize.X)
		end,
		[Roact.Ref] = self.parentFrameRef,
	}, {
		scrollingFrameOuterMargins = Roact.createElement("UIPadding", {
			PaddingRight = UDim.new(0, 4),
		}),
		scrollingFrame = Roact.createElement(isGamepadFocusable and Focusable.ScrollingFrame or "ScrollingFrame", {
			Active = true,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ElasticBehavior = self.props.elasticBehavior,

			CanvasSize = UDim2.new(udim, canvasSizeY),
			AutomaticCanvasSize = self.props.useAutomaticCanvasSize and Enum.AutomaticSize.Y or nil,
			ScrollBarImageColor3 = theme.UIEmphasis.Color,
			ScrollBarImageTransparency = self.scrollBarImageTransparency,
			ScrollBarThickness = scrollBarThickness,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = self.props.ScrollingEnabled,
			CanvasPosition = self.props.CanvasPosition,

			SelectionImageObject = selectionImageObject,
			onFocusGained = isGamepadFocusable and self.onGamepadFocused or nil,
			onFocusLost = isGamepadFocusable and self.onGamepadFocusLost or nil,

			Selectable = self.props.Selectable,

			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,

			[Roact.Event.InputBegan] = self.inputBegan,
			[Roact.Event.InputEnded] = self.inputEnded,
			[Roact.Change.CanvasPosition] = self.canvasPosition,
			[Roact.Change.CanvasSize] = self.props[Roact.Change.CanvasSize],
			[Roact.Event.SelectionChanged] = self.props.onSelectionChanged,
			[Roact.Ref] = self.props.scrollingFrameRef,
		}, joined),
	})
end

function VerticalScrollView:render()
	return withStyle(function(p)
		return self:renderWithProviders(p, nil, self.props.cursor)
	end)
end

function VerticalScrollView:didMount()
	local value = self.parentFrameRef:getValue()
	if value then
		self.updatePaddingBinding(value.AbsoluteSize.X)
	end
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