local CorePackages = game:GetService("CorePackages")
local RobloxGui = game:GetService("CoreGui").RobloxGui
local TextService = game:GetService("TextService")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Constants = require(script.Parent.Parent.Constants)
local FrameHeight = Constants.TopBarFormatting.FrameHeight
local halfFrameHeight = 0.5 * FrameHeight
local yOffset = (FrameHeight - halfFrameHeight) / 2

local UserInputService = game:GetService("UserInputService")

local textSize = TextService:GetTextSize(
	"Developer Console",
	Constants.DefaultFontSize.TopBar,
	Constants.Font.TopBar,
	Vector2.new(0, 0)
)

local LiveUpdateElement = require(script.Parent.Parent.Components.LiveUpdateElement)
local SetDevConsolePosition = require(script.Parent.Parent.Actions.SetDevConsolePosition)

local DevConsoleTopBar = Roact.Component:extend("DevConsoleTopBar")

function DevConsoleTopBar:init()
	self.inputChangedConnection = nil

	self.inputChangedDisconnectRetries = 0

	function self.inputBegan(_, input)
		if self.props.isMinimized then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local absolutePosition = self.ref.current.AbsolutePosition
			local vector3 = Vector3.new(absolutePosition.X, absolutePosition.Y, 0)

			if self.inputChangedConnection then
				self.inputChangedConnection:Disconnect()
				self.inputChangedConnection = nil
			end
			self.inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
				self.inputChanged(nil, input)
			end)

			self:setState({
				startPos = vector3,
				startOffset = input.Position,
				moving = true,
			})

			self.inputChangedDisconnectRetries = 1
		end
	end
	function self.inputChanged(_, input)
		if self.state.moving then
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				local vector = self.state.startPos - self.state.startOffset
				vector += input.Position
				local udim = UDim2.new(0, vector.X, 0, vector.Y)
				self.props.dispatchSetDevConsolePosition(udim)
			end
		elseif self.inputChangedConnection then
			if self.inputChangedDisconnectRetries > 0 then
				self.inputChangedDisconnectRetries -= 1
			else
				self.inputChangedConnection:Disconnect()
				self.inputChangedConnection = nil
			end
		end
	end
	function self.inputEnded(_, input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputState == Enum.UserInputState.End
		then
			if self.inputChangedConnection then
				self.inputChangedConnection:Disconnect()
				self.inputChangedConnection = nil
			end

			self:setState({ moving = false })
		end
	end

	self.ref = Roact.createRef()
end

function DevConsoleTopBar:render()
	local isMinimized = self.props.isMinimized
	local formFactor = self.props.formFactor

	local onMinimizeClicked = self.props.onMinimizeClicked
	local onMaximizeClicked = self.props.onMaximizeClicked
	local onCloseClicked = self.props.onCloseClicked

	local _moving = self.state.moving

	local children = ({})

	children.WindowTitle = Roact.createElement("TextLabel", {
		Text = "Developer Console",
		TextSize = Constants.DefaultFontSize.TopBar,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Constants.Font.TopBar,
		Size = UDim2.new(0, textSize.X, 0, FrameHeight),
		Position = UDim2.new(0, 4, 0, 0),
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local xOffset = textSize.X + 8
	local udim = UDim2.new(0, xOffset, 0, 0)
	local udim_2 = UDim2.new(1, -2 * xOffset, 0, FrameHeight)

	if isMinimized then
		udim = UDim2.new(0, 0, 1, 0)
		udim_2 = UDim2.new(1, 0, 1, 0)
	elseif self.ref.current then
		udim_2 = UDim2.new(0, self.ref.current.AbsoluteSize.X - 2 * textSize.X, 0, FrameHeight)
	end

	local topBarLiveUpdate = self.props.topBarLiveUpdate

	children.LiveStatsModule = Roact.createElement(LiveUpdateElement, {
		topBarLiveUpdate = topBarLiveUpdate,
		size = udim_2,
		position = udim,
	})

	if formFactor == Constants.FormFactor.Large then
		if isMinimized then
			children.MaxButton = Roact.createElement("ImageButton", {
				Size = UDim2.new(0, halfFrameHeight, 0, halfFrameHeight),
				Position = UDim2.new(1, -2 * FrameHeight + yOffset, 0, yOffset),
				BorderColor3 = Color3.new(0, 0, 1),
				BackgroundColor3 = Constants.Color.BaseGray,
				BackgroundTransparency = 1,
				Image = Constants.Image.Maximize,

				[Roact.Event.Activated] = onMaximizeClicked,
			})
		else
			children.MinButton = Roact.createElement("ImageButton", {
				Size = UDim2.new(0, halfFrameHeight, 0, halfFrameHeight),
				Position = UDim2.new(1, -2 * FrameHeight + yOffset, 0, yOffset),
				BorderColor3 = Color3.new(1, 0, 0),
				BackgroundColor3 = Constants.Color.BaseGray,
				BackgroundTransparency = 1,
				Image = Constants.Image.Minimize,

				[Roact.Event.Activated] = onMinimizeClicked,
			})
		end
	end

	children.CloseButton = Roact.createElement("ImageButton", {
		Size = UDim2.new(0, halfFrameHeight, 0, halfFrameHeight),
		Position = UDim2.new(1, -FrameHeight + yOffset, 0, yOffset),
		BorderColor3 = Color3.new(0, 1, 0),
		BackgroundColor3 = Constants.Color.BaseGray,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Image = Constants.Image.Close,
		[Roact.Event.Activated] = onCloseClicked,
	})

	return Roact.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 0, FrameHeight),
		BackgroundColor3 = Constants.Color.Black,
		BackgroundTransparency = 0.5,
		AutoButtonColor = false,
		LayoutOrder = 1,

		[Roact.Ref] = self.ref,

		[Roact.Event.InputBegan] = self.inputBegan,
		[Roact.Event.InputEnded] = self.inputEnded,
	}, children)
end

local function mapDispatchToProps(callback)
	return {
		dispatchSetDevConsolePosition = function(udim)
			callback(SetDevConsolePosition(udim))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(nil, mapDispatchToProps)(DevConsoleTopBar)