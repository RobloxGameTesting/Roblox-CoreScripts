local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)

local VirtualList = Roact.Component:extend("VirtualList")

function VirtualList:init()
	self.scrollingRef = Roact.createRef()
	self.state = {
		canvasPosY = 0,
		absSizeY = 0,
	}

	function self.onScrollPropertyChanged()
		local current = self.scrollingRef.current
		if not current then
			return
		end
		local y = current.CanvasPosition.Y
		local y2 = current.AbsoluteSize.Y
		if y ~= self.state.canvasPosY or y2 ~= self.state.absSizeY then
			self:setState({
				canvasPosY = y,
				absSizeY = y2,
			})
		end
	end
end

function VirtualList:connectScrollListenersIfNeeded()
	local current = self.scrollingRef.current
	if current == self.connectedFrame then
		return
	end
	self:disconnectScrollListeners()
	if not current then
		return
	end
	self.connectedFrame = current
	self.canvasPosConnector = current:GetPropertyChangedSignal("CanvasPosition"):Connect(self.onScrollPropertyChanged)
	self.absSizeConnector = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(self.onScrollPropertyChanged)
	self.onScrollPropertyChanged()
end

function VirtualList:disconnectScrollListeners()
	if self.canvasPosConnector then
		self.canvasPosConnector:Disconnect()
		self.canvasPosConnector = nil
	end
	if self.absSizeConnector then
		self.absSizeConnector:Disconnect()
		self.absSizeConnector = nil
	end
	self.connectedFrame = nil
end

function VirtualList:didMount()
	self:connectScrollListenersIfNeeded()
end

function VirtualList:willUnmount()
	self:disconnectScrollListeners()
end

function VirtualList:didUpdate(p)
	self:connectScrollListenersIfNeeded()

	local current = self.scrollingRef.current
	if not current then
		return
	end

	local y = current.AbsoluteSize.Y
	local y2 = current.CanvasPosition.Y
	if y ~= self.state.absSizeY or y2 ~= self.state.canvasPosY then
		self:setState({ absSizeY = y, canvasPosY = y2 })
	end

	local len = #(p.items or {})
	local len2 = #(self.props.items or {})
	if len == len2 then
		return
	end

	local rowHeight = self.props.rowHeight
	local clamped = math.max(0, len2 * rowHeight - y)
	local canvasPosY = math.min(y2, clamped)

	if canvasPosY ~= current.CanvasPosition.Y then
		current.CanvasPosition = Vector2.new(current.CanvasPosition.X, canvasPosY)
	end
	if canvasPosY ~= self.state.canvasPosY then
		self:setState({ canvasPosY = canvasPosY })
	end
end

function VirtualList:render()
	local items = self.props.items or {}
	local rowHeight = self.props.rowHeight
	local renderItem = self.props.renderItem
	local max = #items

	if max == 0 then
		return Roact.createElement("TextLabel", {
			Size = self.props.size or UDim2.new(1, 0, 1, 0),
			Position = self.props.position,
			LayoutOrder = self.props.layoutOrder,
			Text = self.props.emptyText or "",
			TextColor3 = Constants.Color.Text,
			TextTransparency = 0.5,
			BackgroundTransparency = 1,
		})
	end

	local canvasPosY = self.state.canvasPosY
	local absSizeY = self.state.absSizeY

	local value = math.floor(canvasPosY / rowHeight) - 4 + 1
	local v = math.ceil(absSizeY / rowHeight) + 8
	local value2 = value + v - 1

	value = math.clamp(value, 1, max)
	value2 = math.clamp(value2, 1, max)

	local children = {}
	for i = value, value2 do
		children["row" .. i] = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, rowHeight),
			Position = UDim2.new(0, 0, 0, (i - 1) * rowHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, { Item = renderItem(items[i], i) })
	end

	return Roact.createElement("ScrollingFrame", {
		Size = self.props.size or UDim2.new(1, 0, 1, 0),
		Position = self.props.position,
		LayoutOrder = self.props.layoutOrder,
		CanvasSize = UDim2.new(0, 0, 0, max * rowHeight),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		[Roact.Ref] = self.scrollingRef,
	}, children)
end

return VirtualList