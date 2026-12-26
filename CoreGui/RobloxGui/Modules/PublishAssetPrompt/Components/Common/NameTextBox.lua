local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local Focusable = RoactGamepad.Focusable

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local NameTextBox = Roact.PureComponent:extend("NameTextBox")
local defineFastFlag = game:DefineFastFlag("RemoveNameRegex", false)

local FFlagPublishAssetPromptHandleInvalidUtf8 = require(script.Parent.Parent.Parent.Flags.FFlagPublishAssetPromptHandleInvalidUtf8)

NameTextBox.validateProps = t.strictInterface({
	Size = t.optional(t.UDim2),
	Position = t.optional(t.UDim2),
	centerText = t.optional(t.boolean),
	maxLength = t.optional(t.number),
	onNameUpdated = t.callback,
	LayoutOrder = t.optional(t.number),
	nameTextBoxRef = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	defaultName = t.optional(t.string),
	invalidInputText = t.optional(t.string),
})

NameTextBox.defaultProps = {
	maxLength = 50,
	centerText = true,
	invalidInputText = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.InvalidName"),
}

local function isNameTooLong(text: string, maxLength: number): boolean -- 1 equivalent call inferred from this helper
	local result = utf8.len(utf8.nfcnormalize(text))
	if result == nil then
		return true
	end
	return result > maxLength
end

function NameTextBox:init()
	self:setState({
		name = self.props.defaultName or "",
		lastValidName = "",
		isNameValid = true,
	})

	self.wasInitiallyFocused = false

	function self.tryFocusTextBox()
		if self.wasInitiallyFocused then
			return
		end

		local value = self.props.nameTextBoxRef and self.props.nameTextBoxRef:getValue()
		if value and value:IsDescendantOf(game) then
			value:CaptureFocus()
			self.wasInitiallyFocused = true
		end
	end

	function self.onTextChanged(guiObject)
		local text = guiObject.Text

		local flag = not FFlagPublishAssetPromptHandleInvalidUtf8 or utf8.len(text) ~= nil

		local maxLength = self.props.maxLength
		if flag and isNameTooLong(text, maxLength) then -- inferred equivalent call
			local v = utf8.offset(text, maxLength + 1) - 1
			text = string.sub(text, 1, v)
			guiObject.Text = text
		end

		local isNameValid = flag and self:checkIsNameValid(text)

		local lastValidName = self.state.lastValidName
		if isNameValid then
			lastValidName = guiObject.Text
		end

		self:setState({
			lastValidName = lastValidName,
			isNameValid = isNameValid,
			name = text,
		})

		self.props.onNameUpdated(text, isNameValid)
	end
end

function NameTextBox:checkIsNameValid(text): boolean
	if not defineFastFlag then
		if not string.match(text, "[0-9a-zA-Z_'%s]+$") then
			return false
		end

		if string.sub(text, 1, 1) == " " then
			return false
		end
	end

	return not string.match(text, "^%s*$")
end

function NameTextBox:renderWithProviders(data, callback)
	local font = data.Font
	local theme = data.Theme

	local body = font.Body

	local isNameValid = self.state.isNameValid
	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = self.props.Size,
		Position = self.props.Position,
		LayoutOrder = self.props.LayoutOrder,
	}, {
		TextBoxContainer = Roact.createElement("Frame", {
			BackgroundColor3 = theme.BackgroundMuted.Color,
			LayoutOrder = 1,
			Size = self.props.Size,
		}, {
			Textbox = Roact.createElement(Focusable.TextBox, {
				Text = self.state.name,
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
				TextSize = font.BaseSize * body.RelativeSize,
				PlaceholderColor3 = theme.PlaceHolder.Color,
				PlaceholderText = self.props.defaultName,
				Position = UDim2.fromOffset(6, 0),
				Size = UDim2.new(1, -12, 1, 0),
				TextColor3 = theme.TextDefault.Color,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = if not self.props.centerText then Enum.TextYAlignment.Top else nil,
				OverlayNativeInput = true,
				[Roact.Change.Text] = self.onTextChanged,
				SelectionImageObject = callback(CursorKind.InputFields),
				NextSelectionDown = self.props.NextSelectionDown,

				[Roact.Ref] = self.props.nameTextBoxRef,
				[Roact.Event.AncestryChanged] = self.tryFocusTextBox,
			}, {
				UIPadding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6),
					PaddingTop = if not self.props.centerText then UDim.new(0, 6) else nil,
				}),
			}),
			UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			UIStroke = Roact.createElement("UIStroke", {
				Thickness = 0.5,
				Transparency = theme.Divider.Transparency,
				Color = theme.Divider.Color,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
		}),
		WarningText = not isNameValid and Roact.createElement("TextLabel", {
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,

			Text = self.props.invalidInputText,
			LayoutOrder = 2,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, 0, 0, 20),
			TextColor3 = theme.Alert.Color,
			TextWrapped = true,
			FontFace = normalizeFontFace(data.Tokens.Typography.BodyLarge.Font),
			TextSize = 12,
		}),
	})
end

function NameTextBox:render()
	return withStyle(function(data)
		return withSelectionCursorProvider(function(callback)
			return self:renderWithProviders(data, callback)
		end)
	end)
end

function NameTextBox:didMount()
	self.tryFocusTextBox()
end

return NameTextBox