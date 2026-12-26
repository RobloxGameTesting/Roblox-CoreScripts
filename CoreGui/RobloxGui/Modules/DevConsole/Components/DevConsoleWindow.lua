local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui").RobloxGui
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local setMouseVisibility = require(script.Parent.Parent.Util.setMouseVisibility)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local parent = script.Parent.Parent

local Constants = require(parent.Constants)
local FrameHeight = Constants.TopBarFormatting.FrameHeight
local WindowPadding = Constants.Padding.WindowPadding
local MinSize = Constants.MainWindowInit.MinSize

local components = parent.Components
local DevConsoleTopBar = require(components.DevConsoleTopBar)
local FFlagLuauHeapProfilerFoundationUI = require(components.LuauHeap.FFlagLuauHeapProfilerFoundationUI)

local Actions = script.Parent.Parent.Actions
local ChangeDevConsoleSize = require(Actions.ChangeDevConsoleSize)
local SetDevConsoleVisibility = require(Actions.SetDevConsoleVisibility)
local SetDevConsoleMinimized = require(Actions.SetDevConsoleMinimized)

local DevConsoleWindow = Roact.PureComponent:extend("DevConsoleWindow")

function DevConsoleWindow:onMinimizeClicked()
	self.props.dispatchSetDevConsoleMinimized(true)
end

function DevConsoleWindow:onMaximizeClicked()
	self.props.dispatchSetDevConsoleMinimized(false)
end

function DevConsoleWindow:onCloseClicked()
	self.props.onCloseCallback(false)
	self.props.dispatchSetDevConsolVisibility(false)
end

function DevConsoleWindow:init()
	function self:setDevConsoleSize(absolutePosition, position)
		local dx = position.X - absolutePosition.X
		local dy = position.Y - absolutePosition.Y

		local xOffset = dx < MinSize.X and MinSize.X or dx
		local yOffset = dy < MinSize.Y and MinSize.Y or dy

		self.props.dispatchChangeDevConsoleSize(UDim2.new(0, xOffset, 0, yOffset))
	end

	function self.resizeInputBegan(_, input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local inputChangedConnection, inputEndedConnection

			local function onInputChanged(input)
				local absolutePosition = self.ref.current.AbsolutePosition
				local position = input.Position
				self:setDevConsoleSize(absolutePosition, position)
			end

			local function onInputEnded(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					inputChangedConnection:Disconnect()
					inputEndedConnection:Disconnect()
				end
			end

			inputChangedConnection = UserInputService.InputChanged:Connect(onInputChanged)
			inputEndedConnection = UserInputService.InputEnded:Connect(onInputEnded)
		end
	end

	function self.doGamepadMenuButton(input, gameProcessed: boolean)
		if self.props.isVisible then
			if FFlagLuauHeapProfilerFoundationUI and gameProcessed and input.KeyCode == Enum.KeyCode.Escape then
				return
			end
			local isButtonStart = input.KeyCode == Enum.KeyCode.ButtonStart or input.KeyCode == Enum.KeyCode.Escape
			if isButtonStart then
				self.props.dispatchSetDevConsolVisibility(false)
			end
		end
	end

	self.ref = Roact.createRef()

	self.state = { resizing = false }
end

function DevConsoleWindow:didMount()
	delay(0, function()
		if self.ref.current then
			local absolutePosition = self.ref.current.AbsolutePosition
			local absolutePosition2 = self.ref.current.ResizeButton.AbsolutePosition
			self:setDevConsoleSize(absolutePosition, absolutePosition2)
		end
	end)
	setMouseVisibility(self.props.isVisible)

	self.gamepadMenuListener = UserInputService.InputBegan:Connect(self.doGamepadMenuButton)
end

function DevConsoleWindow:willUnmount()
	if GuiService.SelectedCoreObject == self.ref.current then
		GuiService.SelectedCoreObject = nil
	end

	self.gamepadMenuListener:Disconnect()
end

function DevConsoleWindow:didUpdate(p, _)
	setMouseVisibility(self.props.isVisible)

	if self.props.isMinimized and GuiService.SelectedCoreObject == self.ref.current then
		GuiService.SelectedCoreObject = nil
	elseif self.props.isVisible ~= p.isVisible or self.props.currTabIndex ~= p.currTabIndex then
		local lastInputType = UserInputService:GetLastInputType()
		if Enum.UserInputType.Gamepad1 == lastInputType and self.props.isVisible then
			GuiService.SelectedCoreObject = self.ref.current
		else
			GuiService.SelectedCoreObject = nil
		end
	end
end

function DevConsoleWindow:render()
	local isVisible = self.props.isVisible
	local formFactor = self.props.formFactor
	local isDeveloperView = self.props.isDeveloperView
	local currTabIndex = self.props.currTabIndex
	local tabList = self.props.tabList

	local isMinimized = self.props.isMinimized
	local position = self.props.position
	local size = self.props.size

	local _resizing = self.state.resizing

	local size2 = size
	local udim = UDim2.new()

	local children = ({})
	local borderSizePixel = 16

	if formFactor ~= Constants.FormFactor.Large then
		local absoluteSize = RobloxGui.AbsoluteSize
		size = UDim2.new(0, absoluteSize.X, 0, absoluteSize.Y)
		position = UDim2.new(0, 0, 0, 0)

		udim = UDim2.new(0, 16, 0, 0)
		size2 = size + UDim2.new(0, -32, 0, 0)

		borderSizePixel = 0
	end

	children.UIListLayout = Roact.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, WindowPadding),
	})

	if isMinimized then
		children.TopBar = Roact.createElement(DevConsoleTopBar, {
			LayoutOrder = 1,
			formFactor = formFactor,
			isMinimized = true,
			onMinimizeClicked = function()
				self:onMinimizeClicked()
			end,
			onMaximizeClicked = function()
				self:onMaximizeClicked()
			end,
			onCloseClicked = function()
				self:onCloseClicked()
			end,
		})

		return Roact.createElement("Frame", {
			Position = UDim2.new(1, -500, 1, -2 * FrameHeight),
			Size = UDim2.new(0, 500, 0, 2 * FrameHeight),
			BackgroundColor3 = Color3.new(0, 0, 0),
			Transparency = Constants.MainWindowInit.Transparency,
			Active = true,
			AutoLocalize = false,
			Visible = isVisible,
			Selectable = true,
			BorderColor3 = Constants.Color.BaseGray,

			[Roact.Ref] = self.ref,
		}, children)
	end
	children.TopBar = Roact.createElement(DevConsoleTopBar, {
		LayoutOrder = 1,
		formFactor = formFactor,
		isMinimized = false,
		onMinimizeClicked = function()
			self:onMinimizeClicked()
		end,
		onMaximizeClicked = function()
			self:onMaximizeClicked()
		end,
		onCloseClicked = function()
			self:onCloseClicked()
		end,
	})

	local yOffset = FrameHeight + 2 * WindowPadding
	local size3 = size2 - UDim2.new(0, 0, 0, yOffset)

	if self.ref.current and isVisible and tabList then
		local tab = tabList[currTabIndex]
		if tab then
			children.MainView = Roact.createElement(tab.tab, {
				size = size3,
				formFactor = formFactor,
				isDeveloperView = isDeveloperView,
				tabList = tabList,
			})
		end
	end

	return Roact.createElement("Frame", {
		Position = position,
		Size = size,
		Visible = isVisible,
		BackgroundColor3 = Color3.new(0, 0, 0),
		Transparency = Constants.MainWindowInit.Transparency,
		BorderColor3 = Constants.Color.BaseGray,
		BorderSizePixel = borderSizePixel,
		Active = true,
		AutoLocalize = false,
		Selectable = false,

		[Roact.Ref] = self.ref,
	}, {
		DevConsoleUI = Roact.createElement("Frame", {
			Size = size2,
			Position = udim,
			BackgroundTransparency = 1,
		}, children),

		ResizeButton = Roact.createElement("ImageButton", {
			Position = UDim2.new(1, 0, 1, 0),
			Size = UDim2.new(0, borderSizePixel, 0, borderSizePixel),
			BackgroundColor3 = Color3.new(0, 0, 0),
			Modal = true,

			[Roact.Event.InputBegan] = self.resizeInputBegan,
		}),
	})
end

local function mapStateToProps(props, _)
	return {
		isVisible = props.DisplayOptions.isVisible,
		isMinimized = props.DisplayOptions.isMinimized,
		position = props.DisplayOptions.position,
		size = props.DisplayOptions.size,
		isDeveloperView = props.MainView.isDeveloperView,
		currTabIndex = props.MainView.currTabIndex,
		tabList = props.MainView.tabList,
	}
end

local function mapDispatchToProps(callback)
	return {
		dispatchChangeDevConsoleSize = function(udim)
			callback(ChangeDevConsoleSize(udim))
		end,
		dispatchSetDevConsolVisibility = function(p)
			callback(SetDevConsoleVisibility(p))
		end,
		dispatchSetDevConsoleMinimized = function(p)
			callback(SetDevConsoleMinimized(p))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(DevConsoleWindow)