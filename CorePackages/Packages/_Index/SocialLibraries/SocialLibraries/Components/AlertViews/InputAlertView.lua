local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Components = SocialLibraries.Components

local UserInputService = dependencies.UserInputService

local AlertViewBuilder = require(Components.AlertViewBuilder.AlertViewBuilder)

local InputAlertView = Roact.Component:extend("InputAlertView")
InputAlertView.defaultProps = {
	titleText = "TestTitle",
	cancelText = "TestCancel",
	confirmText = "TestConfirm",
	warningText = nil,
	inputText = "TestInput",
	maxCharacters = 150,

	onActivated = function() end,

	onModalClose = function() end,

	screenSize = Vector2.new(0, 0),

	soakAreaColor3 = Color3.fromRGB(0, 0, 255),
	soakAreaTransparency = 0.9,
	shouldAdjustForKeyboard = true,
}

function InputAlertView:init()
	self.ref = Roact.createRef()
	function self.onTextChanged(inputText)
		self:setState({
			inputText = inputText,
			inputLengthExceeded = #inputText > self.props.maxCharacters,
		})
	end

	function self.onButtonActivated()
		self.closing = true
	end

	function self.updateModalPosition()
		self:setState({
			keyboardOffset = UserInputService.OnScreenKeyboardVisible
				and self.state.yPosition
					+ self.ref:getValue().AbsoluteSize.Y
					- UserInputService.OnScreenKeyboardPosition.Y
				or 0,
		})
	end

	function self.onModalStayOpen()
		self.closing = false

		if self.props.shouldAdjustForKeyboard then
			self.updateModalPosition()
		end
	end

	if self.props.shouldAdjustForKeyboard then
		self.keyboardConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:connect(function()
				spawn(function()
					if not self.isMounted or self.closing then
						return
					end

					self.updateModalPosition()
				end)
			end)
	end

	function self.onPositionChanged(guiObject)
		if not self.isMounted then
			return
		end

		if guiObject.AbsolutePosition.Y ~= self.state.yPosition then
			self:setState({ yPosition = guiObject.AbsolutePosition.Y })
		end
	end

	self.closing = false

	self.state = {
		inputText = self.props.inputText,
		inputLengthExceeded = false,
		keyboardOffset = 0,
		yPosition = 0,
	}
end

function InputAlertView:render()
	local props = self.props

	local maxCharacters = props.maxCharacters

	local buttons = if not props.displayFailed
		then {
			{
				buttonType = ButtonType.Secondary,
				props = {
					text = props.cancelText,
					onActivated = function() end,
				},
			},
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					text = props.confirmText,
					isDisabled = self.state.inputLengthExceeded,
					onActivated = props.onActivated,
				},
			},
		}
		else {
			{
				buttonType = ButtonType.Alert,
				props = {
					text = props.failedText,
					onActivated = props.onActivated,
				},
			},
		}

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, -self.state.keyboardOffset),
		Transparency = 1,
		[Roact.Change.AbsolutePosition] = self.onPositionChanged,
		[Roact.Ref] = self.ref,
	}, {
		AlertView = Roact.createElement(AlertViewBuilder, {
			buttons = buttons,
			inputLengthExceeded = self.state.inputLengthExceeded,
			onActivated = self.onButtonActivated,
			onModalClose = props.onModalClose,
			onModalStayOpen = self.onModalStayOpen,
			soakAreaColor3 = self.props.soakAreaColor3,
			soakAreaTransparency = self.props.soakAreaTransparency,
			textboxes = {
				InputBox = {
					belowText = maxCharacters and #self.state.inputText .. "/" .. maxCharacters,
					belowTextAlignment = Enum.TextXAlignment.Right,
					LayoutOrder = 1,
					onTextChanged = self.onTextChanged,
					PlaceholderText = props.placeholderText,
					Text = props.inputText,
					warningText = self.props.warningText,
				},
			},
			title = props.titleText,
			screenSize = props.screenSize,
		}),
	})
end

function InputAlertView:didMount()
	self.isMounted = true
end

function InputAlertView:willUnmount()
	self.isMounted = false

	if self.keyboardConnection then
		self.keyboardConnection:Disconnect()
		self.keyboardConnection = nil
	end
end

return InputAlertView