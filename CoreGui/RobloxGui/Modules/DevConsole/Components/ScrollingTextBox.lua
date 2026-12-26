local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)

local ScrollingTextBox = Roact.Component:extend("ScrollingTextBox")

function ScrollingTextBox:init(p)
	local textSize = TextService:GetTextSize("A", p.TextSize, p.Font, Vector2.new(0, 0))

	function self.adjustOffset()
		if self.clipBox.current and self.textboxRef.current then
			local fontDims = self.state.fontDims
			local v = self.textboxRef.current.CursorPosition - 1
			local difference = v - math.ceil(self.state.innerXOffset / fontDims.X)

			local rounded = math.floor(self.clipBox.current.AbsoluteSize.X * 0.9 / fontDims.X)

			if difference > rounded then
				self:setState({
					innerXOffset = (v - rounded) * fontDims.X,
				})
			elseif difference < 0 then
				self:setState({
					innerXOffset = v * fontDims.X,
				})
			end
		end
	end

	self.clipBox = Roact.createRef()
	self.textboxRef = self.props.forwardRef or Roact.createRef()

	self.state = {
		fontDims = textSize,
		innerXOffset = 0,
	}
end

function ScrollingTextBox:didMount()
	if not self.onFocusConnection then
		self.onFocusConnection = UserInputService.InputBegan:Connect(function(input)
			if self.textboxRef.current and self.textboxRef.current:IsFocused() then
				if input.KeyCode == Enum.KeyCode.Home then
					self.textboxRef.current.CursorPosition = 0
				elseif input.KeyCode == Enum.KeyCode.End then
					self.textboxRef.current.CursorPosition = #self.textboxRef.current.text + 1
				else
					self.adjustOffset()
				end
			end
		end)
	end
end

function ScrollingTextBox:willUnmount()
	if self.onFocusConnection then
		self.onFocusConnection:Disconnect()
		self.onFocusConnection = nil
	end
end

function ScrollingTextBox:render()
	local position = self.props.Position
	local size = self.props.Size
	local placeholderText = self.props.PlaceholderText

	local textColor3 = self.props.TextColor3
	local textSize = self.props.TextSize
	local font = self.props.Font
	local text = self.props.Text

	local clearTextOnFocus = self.props.ClearTextOnFocus
	local showNativeInput = self.props.ShowNativeInput

	local textBoxFocusLost = self.props.TextBoxFocusLost

	local innerXOffset = self.state.innerXOffset

	return Roact.createElement("Frame", {
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		ClipsDescendants = true,

		[Roact.Ref] = self.clipBox,
	}, {
		TextBox = Roact.createElement("TextBox", {
			Position = UDim2.new(0, -innerXOffset, 0, 0),
			Size = UDim2.new(1, innerXOffset, 1, 0),
			BackgroundTransparency = 1,

			ShowNativeInput = showNativeInput,
			ClearTextOnFocus = clearTextOnFocus,
			TextColor3 = textColor3,
			TextXAlignment = 0,
			TextSize = textSize,
			Text = text,
			Font = font,
			PlaceholderText = placeholderText,
			[Roact.Ref] = self.textboxRef,
			[Roact.Change.CursorPosition] = self.adjustOffset,
			[Roact.Event.FocusLost] = textBoxFocusLost,
		}),
	})
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		ScrollingTextBox,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)