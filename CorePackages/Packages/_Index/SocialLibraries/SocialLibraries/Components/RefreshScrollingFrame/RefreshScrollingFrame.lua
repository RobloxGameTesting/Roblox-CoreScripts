local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local Otter = dependencies.Otter
local t = dependencies.t
local Cryo = dependencies.Cryo
local withStyle = UIBlox.Style.withStyle
local getIconSize = UIBlox.App.ImageSet.getIconSize

local ExternalEventConnection = require(script.Parent.ExternalEventConnection)
local Spinner = require(script.Parent.Spinner)

local iconSize = getIconSize(UIBlox.App.ImageSet.Enum.IconSize.Medium)

local _ = {
	Start = -240,
	End = 0,
}

local _ = {
	Start = 1,
	End = 0,
}

local options = {
	dampingRatio = 1,
	frequency = 3.5,
}

local function lerp(p, p2, p3: number) -- 3 equivalent calls inferred from this helper
	p3 = math.min(1, math.max(0, p3))

	return p * (1 - p3) + p2 * p3
end

local RefreshScrollingFrameNew = Roact.PureComponent:extend("RefreshScrollingFrameNew")

RefreshScrollingFrameNew.defaultProps = {
	ScrollingElement = "ScrollingFrame",
	refreshThreshold = 52,

	scrollingElementProps = {},
}

RefreshScrollingFrameNew.validateProps = t.interface({
	ScrollingElement = t.union(t.string, t.callback, t.table),
	scrollingElementProps = t.optional(t.table),

	refreshThreshold = t.number,
	forwardRef = t.optional(t.table),
	onCanvasPositionChangedCallback = t.optional(t.callback),
	onStatusBarTapped = t.optional(t.callback),
	refresh = t.optional(t.callback),
	usesBuilderIcon = t.optional(t.boolean),

	[Roact.Children] = t.optional(t.any),
})

function RefreshScrollingFrameNew:init()
	self.state = { isRefreshing = false }

	self.startHeight = 0

	self.isUserInteracting = false

	local forwardRef = self.props.forwardRef

	assert(
		type(forwardRef) ~= "function",
		("%s does not support function ref forwarding"):format(tostring(RefreshScrollingFrameNew))
	)

	self.scrollingFrameRef = forwardRef or Roact.createRef()
	self.spinnerFrameRef = Roact.createRef()
	self.spinnerRef = Roact.createRef()

	function self.updateSpinner(yOffset)
		if self.spinnerFrameRef.current then
			self.spinnerFrameRef.current.Size = UDim2.new(1, 0, 0, yOffset)
			local refreshThreshold = self.props.refreshThreshold

			local ratio = yOffset / refreshThreshold
			if self.props.usesBuilderIcon then
				self.spinnerRef.current.TextTransparency = lerp(1, 0, ratio) -- inferred equivalent call
			else
				self.spinnerRef.current.ImageTransparency = lerp(1, 0, ratio) -- inferred equivalent call
			end

			local isRefreshing = self.state.isRefreshing
			if not isRefreshing then
				self.spinnerRef.current.Rotation = lerp(-240, 0, ratio) -- inferred equivalent call
			end
		end
	end

	self.motor = Otter.createSingleMotor(0)
	self.motor:onStep(self.updateSpinner)

	function self.resetSpinner()
		self.motor:setGoal(Otter.spring(0, options))
	end

	function self.scrollBack()
		if self.scrollingFrameRef.current then
			if UserGameSettings.ReducedMotion then
				self.scrollingFrameRef.current.CanvasPosition = Vector2.new(0, 0)
			else
				self.scrollingFrameRef.current:ScrollToTop()
			end
		end
	end

	function self.dispatchRefresh()
		local refresh = self.props.refresh
		local refreshThreshold = self.props.refreshThreshold
		local isRefreshing = self.state.isRefreshing

		if refresh == nil then
			return
		end

		if not isRefreshing then
			self:setState({ isRefreshing = true })

			self.motor:setGoal(Otter.spring(refreshThreshold, options))

			local function onRefreshComplete()
				if self.isMounted then
					self:setState({ isRefreshing = false })
					self.resetSpinner()
				end
			end

			refresh():andThen(onRefreshComplete, onRefreshComplete)
		end
	end

	function self.onInputBegan(_)
		if not self.isUserInteracting then
			self.startHeight = self.scrollingFrameRef.current.CanvasPosition.Y
		end

		self.isUserInteracting = true
	end

	function self.onInputEnded(_)
		self.isUserInteracting = false

		local startHeight = self.startHeight
		self.startHeight = 0

		if self.props.refresh ~= nil and self.scrollingFrameRef.current then
			local v = -self.scrollingFrameRef.current.CanvasPosition.Y
			local refreshThreshold = self.props.refreshThreshold

			if v > refreshThreshold and v > startHeight then
				self.dispatchRefresh()
			elseif v > 0 then
				self.resetSpinner()
			end
		end
	end

	function self.statusBarTapCallback()
		if self.props.onStatusBarTapped then
			self.props.onStatusBarTapped()
		end
		self.scrollBack()
	end

	function self.onCanvasPositionChanged(scrollingFrame)
		if self.props.onCanvasPositionChangedCallback ~= nil then
			self.props.onCanvasPositionChangedCallback(scrollingFrame)
		end

		if self.props.refresh ~= nil and self.isUserInteracting and not self.state.isRefreshing then
			local v = -scrollingFrame.CanvasPosition.Y
			local refreshThreshold = self.props.refreshThreshold

			if v >= 0 and v <= refreshThreshold then
				self.motor:setGoal(Otter.instant(v))
			end
		end
	end

	function self.onCanvasSizeChanged(p)
		if self.props.onCanvasSizeChangedCallback ~= nil then
			self.props.onCanvasSizeChangedCallback(p)
		end
	end
end

function RefreshScrollingFrameNew:didMount()
	self.isMounted = true
	self.resetSpinner()
end

function RefreshScrollingFrameNew:willUnmount()
	self.isMounted = false

	self.motor:destroy()
	self.motor = nil
end

function RefreshScrollingFrameNew:render()
	local children = self.props[Roact.Children]
	local isRefreshing = self.state.isRefreshing

	return withStyle(function(_)
		return Roact.createElement(
			self.props.ScrollingElement,
			Cryo.Dictionary.join({
				[Roact.Change.CanvasPosition] = self.onCanvasPositionChanged,
				[Roact.Change.CanvasSize] = self.onCanvasSizeChanged,
				[Roact.Ref] = self.scrollingFrameRef,
			}, self.props.scrollingElementProps),
			{
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				SpinnerFrame = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					ClipsDescendants = false,
					[Roact.Ref] = self.spinnerFrameRef,
				}, {
					Spinner = Roact.createElement(Spinner, {
						Size = UDim2.new(0, iconSize, 0, iconSize),
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 1, 0),
						isSpinning = isRefreshing,
						[Roact.Ref] = self.spinnerRef,
					}),
				}),
				Content = Roact.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 1, 0),
				}, children),
				inputBegan = Roact.createElement(ExternalEventConnection, {
					event = UserInputService.InputBegan,
					callback = self.onInputBegan,
				}),
				inputEnded = Roact.createElement(ExternalEventConnection, {
					event = UserInputService.InputEnded,
					callback = self.onInputEnded,
				}),
				statusBarTapped = Roact.createElement(ExternalEventConnection, {
					event = UserInputService.StatusBarTapped,
					callback = self.statusBarTapCallback,
				}),
			}
		)
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		RefreshScrollingFrameNew,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)