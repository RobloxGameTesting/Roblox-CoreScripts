local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local Cryo = dependencies.Cryo
local Roact = dependencies.Roact

local TestStyle = require(SocialLibraries.Components.Style.TestStyle)
local CallbackInputBox = require(script.Parent.CallbackInputBox)
local getTextBoundsAsync = dependencies.Foundation.Utility.getTextBoundsAsync
local normalizeFontFace = dependencies.Foundation.Utility.normalizeFontFace

local InputBoxWithCharacterCounter = Roact.PureComponent:extend("InputBoxWithCharacterCounter")
InputBoxWithCharacterCounter.defaultProps = {
	initialInputText = "",

	validInputTextColor3 = Color3.fromRGB(0, 255, 0),
	validInputTextTransparency = 0,
	invalidInputTextColor3 = Color3.fromRGB(255, 0, 0),
	invalidInputTextTransparency = 0,
	counterTextPadding = 0,
	characterLimit = 150,

	style = TestStyle,
}

function InputBoxWithCharacterCounter:init()
	self.state = { inputText = self.props.initialInputText }

	function self.textChangedCallback(inputText: string)
		self:setState({ inputText = inputText })
	end

	self.isMounted = false
	self.measurementId = 0

	function self.measureText()
		local style = self.props.style
		local measuredText = #self.state.inputText .. "/" .. self.props.characterLimit
		local font = style.Font.CaptionSubHeader.Font
		local measuredFontSize = style.Font.BaseSize * style.Font.CaptionSubHeader.RelativeSize
		if
			self.measuredText == measuredText
			and self.measuredFont == font
			and self.measuredFontSize == measuredFontSize
		then
			return
		end

		self.measuredText = measuredText
		self.measuredFont = font
		self.measuredFontSize = measuredFontSize
		self.measurementId += 1
		local measurementId = self.measurementId

		task.spawn(function()
			local textBoundsAsync = getTextBoundsAsync(measuredText, font, measuredFontSize)
			if self.isMounted and self.measurementId == measurementId then
				self:setState({ textBounds = textBoundsAsync })
			end
		end)
	end
end

function InputBoxWithCharacterCounter:didMount()
	self.isMounted = true
	self.measureText()
end

function InputBoxWithCharacterCounter:didUpdate()
	self.measureText()
end

function InputBoxWithCharacterCounter:willUnmount()
	self.isMounted = false
	self.measurementId += 1
end

function InputBoxWithCharacterCounter:render()
	local style = self.props.style

	local len = #self.state.inputText
	local text = len .. "/" .. self.props.characterLimit
	local font = style.Font.CaptionSubHeader.Font
	local textSize = style.Font.BaseSize * style.Font.CaptionSubHeader.RelativeSize

	local textBounds = self.state.textBounds or Vector2.new(0, textSize)
	local inputTextColor, inputTextTransparency
	local y = textBounds.Y

	if self.props.characterLimit >= len then
		inputTextColor = self.props.validInputTextColor3
		inputTextTransparency = self.props.validInputTextTransparency
	else
		inputTextColor = self.props.invalidInputTextColor3
		inputTextTransparency = self.props.invalidInputTextTransparency
	end

	local joined = Cryo.Dictionary.join(self.props, {
		inputText = self.state.inputText,
		textChangedCallback = self.textChangedCallback,
	})

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),

		inputBoxContainer = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, -y),
			LayoutOrder = 1,
		}, {
			border = Roact.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(3, 3, 4, 4),
				Image = "rbxasset://textures/ui/LuaChat/9-slice/input-default.png",
			}),

			inputBox = Roact.createElement(CallbackInputBox, joined),
		}),

		characterCounter = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, y),
			LayoutOrder = 2,
		}, {
			layout = Roact.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
			}),

			padding = Roact.createElement("UIPadding", {
				PaddingRight = UDim.new(0, self.props.counterTextPadding),
			}),

			characterCountLabel = Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,

				Text = text,
				TextColor3 = inputTextColor,
				TextTransparency = inputTextTransparency,
				TextSize = textSize,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Top,
				FontFace = normalizeFontFace(font),
			}),
		}),
	})
end

return InputBoxWithCharacterCounter