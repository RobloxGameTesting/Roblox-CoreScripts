local UserInputService = game:GetService("UserInputService")
local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local RoactRodux = require(parent.RoactRodux)
local RoactAppExperiment = require(parent.RoactAppExperiment)

local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GetImageData = require(parent.RobloxAppAssets).GetImageData

local AreaTest = require(AuthCommon.Utils.AreaTest)

local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local GetFFlagLuaAppFixSelectionCursor = require(parent.SharedFlags).GetFFlagLuaAppFixSelectionCursor

local GetFFlagEnableTextFieldContentType = require(parent.SharedFlags).GetFFlagEnableTextFieldContentType

local GetFFlagLuaAppEnableOpenTypeSupport = require(parent.SharedFlags).GetFFlagLuaAppEnableOpenTypeSupport

local guiObjectInputSink = game:GetEngineFeature("GuiObjectInputSink")

local defineFastFlag = game:DefineFastFlag("EnableKeyboardVisibilityCheckOnPasswordFocus", false)

local enableAndroidPasswordSuggestion = game:GetEngineFeature("EnableAndroidPasswordSuggestion")

local FFlagAndroidPasswordSuggestionExperimentEnrollmentBypass = require(parent.SharedFlags).FFlagAndroidPasswordSuggestionExperimentEnrollmentBypass

local SharedFlags = require(parent.SharedFlags)
local FStringLuaMultiPageSignupIxpLayer = SharedFlags.FStringLuaMultiPageSignupIxpLayer

local PasswordBox = Roact.PureComponent:extend("PasswordBox")

function PasswordBox:init()
	self.state = {
		hidePassword = true,
		containerSize = Vector2.new(0, 0),
	}

	function self.getHidePassword()
		local props = self.props
		if props.hidePassword ~= nil then
			return props.hidePassword
		end
		return self.state.hidePassword
	end

	self.isMounted = false
	self.passwordBoxRef = Roact.createRef()

	local ref = Roact.createRef()
	function self.getPasswordTextBoxRef()
		local props = self.props
		return props.TextBoxRef or ref
	end

	function self.isTouchPositionInPasswordBox(position)
		if not self.passwordBoxRef.current then
			return false
		end

		local absolutePosition = self.passwordBoxRef.current.AbsolutePosition
		local absoluteSize = self.passwordBoxRef.current.AbsoluteSize

		return AreaTest.IsPointInRect(Rect.new(absolutePosition, absolutePosition + absoluteSize), position)
	end

	self.tapBeganInTextbox = false
	function self.tapEventBegan(position, _)
		local props = self.props

		if props.CentralOverlayBlocksInput and props.centralOverlay and props.centralOverlay.OverlayType ~= nil then
			return
		end

		if defineFastFlag and not UserInputService.OnScreenKeyboardVisible then
			return
		end

		self.tapBeganInTextbox = self.isTouchPositionInPasswordBox(position)
		local current = self.getPasswordTextBoxRef().current
		local focusedTextBox = UserInputService:GetFocusedTextBox()

		if current and focusedTextBox ~= current and self.tapBeganInTextbox and props.CaptureFocusOnTapStart then
			if focusedTextBox then
				focusedTextBox:ReleaseFocus()
			end

			current:CaptureFocus()
		end
	end

	function self.tapEventEnded(position, _)
		if self.tapBeganInTextbox then
			self.tapBeganInTextbox = false
			return
		end

		local focusedTextBox = UserInputService:GetFocusedTextBox()
		local current = self.getPasswordTextBoxRef().current

		if not focusedTextBox or focusedTextBox ~= current then
			return
		end

		if not self.isTouchPositionInPasswordBox(position) then
			current:ReleaseFocus()
		end
	end

	function self.onAbsoluteSizeChanged(guiObject)
		local containerSize = self.state.containerSize
		local absoluteSize = guiObject.AbsoluteSize
		if absoluteSize.X > 0 and absoluteSize.Y > 0 and containerSize ~= absoluteSize then
			spawn(function()
				if self.isMounted then
					self:setState({ containerSize = absoluteSize })
				end
			end)
		end
	end

	function self.onTogglerActivated(_)
		local props = self.props
		local onToggleCallback = props.onToggleCallback
		local hidePassword = self.getHidePassword()

		if onToggleCallback then
			onToggleCallback(hidePassword)
		end

		if self.isMounted then
			self:setState({
				hidePassword = not hidePassword,
			})
		end
	end

	function self.shouldTakeInput(input): boolean
		local props = self.props
		if props.Disabled then
			return false
		end

		local isMouseButton1 = input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		return not props.ManualFocusRelease and isMouseButton1
	end
end

PasswordBox.defaultProps = {
	TextXAlignment = Enum.TextXAlignment.Left,
	PaddingX = 10,
	PaddingY = 7,
	ClearTextOnFocus = false,
	IsKeyboardOverlayUsed = true,
}

function PasswordBox:didMount()
	local props = self.props
	self.isMounted = true

	if props.IsKeyboardOverlayUsed then
		self.inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if self.shouldTakeInput(input) then
				self.tapEventBegan(input.Position, gameProcessed)
			end
		end)

		self.inputEndedConnection = UserInputService.InputEnded:Connect(function(input, gameProcessed)
			if self.shouldTakeInput(input) then
				self.tapEventEnded(input.Position, gameProcessed)
			end
		end)
	end
end

function PasswordBox:willUnmount()
	local props = self.props
	self.isMounted = false
	if props.IsKeyboardOverlayUsed then
		if self.inputBeganConnection then
			self.inputBeganConnection:disconnect()
		end
		if self.inputEndedConnection then
			self.inputEndedConnection:disconnect()
		end
	end
end

function PasswordBox:render()
	if GetFFlagLuaAppFixSelectionCursor() then
		return withSelectionCursorProvider(function(callback)
			return self:renderWithSelectionCursor(callback)
		end)
	end
	return self:renderWithSelectionCursor(nil)
end

function PasswordBox:renderWithSelectionCursor(callback)
	local props = self.props
	local size = props.Size
	local position = props.Position
	local layoutOrder = props.LayoutOrder
	local text = props.Text
	local textSize = props.TextSize
	local placeholderText = props.PlaceholderText
	local textXAlignment = props.TextXAlignment
	local textColor = props.TextColor
	local placeholderColor = props.PlaceholderColor
	local clearTextOnFocus = props.ClearTextOnFocus

	local color = props.Color
	local transparency = props.Transparency
	local textTransparency = props.TextTransparency

	local returnKeyType = props.ReturnKeyType

	local nextSelectionDown = props.NextSelectionDown
	local nextSelectionLeft = props.NextSelectionLeft
	local nextSelectionRight = props.NextSelectionRight
	local nextSelectionUp = props.NextSelectionUp

	local paddingX = props.PaddingX
	local paddingY = props.PaddingY

	local hidePassword = self.getHidePassword()
	local y = self.state.containerSize.Y
	local onFocused = props.onFocused
	local onFocusLost = props.onFocusLost
	local onMouseEnter = props.onMouseEnter
	local onMouseLeave = props.onMouseLeave

	local enablePasswordSuggestion = props.IsNewPassword and props.enablePasswordSuggestion

	local password = enablePasswordSuggestion and enableAndroidPasswordSuggestion and Enum.TextInputType.NewPassword
		or Enum.TextInputType.Password

	local passwordShown = enablePasswordSuggestion
		and enableAndroidPasswordSuggestion
		and Enum.TextInputType.NewPasswordShown
		or GetFFlagEnableTextFieldContentType() and Enum.TextInputType.PasswordShown
		or Enum.TextInputType.NoSuggestions

	return withStyle(function(p)
		local selectionImageObject
		if GetFFlagLuaAppFixSelectionCursor() then
			selectionImageObject = callback(CursorKind.InputButton)
		end
		return Roact.createElement(ImageSetLabel, {
			Size = size,
			Position = position,
			LayoutOrder = layoutOrder,
			BackgroundTransparency = 1,
			Image = GetImageData("LuaApp/buttons/buttonFill") or "LuaApp/buttons/buttonFill",
			ImageColor3 = color,
			ImageTransparency = transparency,
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 9, 9),
			[Roact.Ref] = self.passwordBoxRef,
			[Roact.Change.AbsoluteSize] = self.onAbsoluteSizeChanged,
		}, {
			TextBoxContainer = Roact.createElement("Frame", {
				Size = UDim2.new(1, -y, 1, 0),
				BackgroundTransparency = 1,
			}, {
				TextBox = Roact.createElement("TextBox", {
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Text = text,
					PlaceholderText = placeholderText,
					PlaceholderColor3 = placeholderColor,
					FontFace = normalizeFontFace(p.Tokens.Typography.BodyLarge.Font),
					InputSink = if guiObjectInputSink then Enum.InputSink.None else nil,
					OpenTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport()
						then OpenTypeSupport:getPasswordStylisticAlternative()
						else nil,

					TextSize = textSize,
					TextColor3 = textColor,
					TextTransparency = textTransparency,
					TextXAlignment = textXAlignment,
					TextYAlignment = Enum.TextYAlignment.Center,
					BackgroundTransparency = 1,
					ClearTextOnFocus = clearTextOnFocus,
					OverlayNativeInput = true,
					ManualFocusRelease = props.IsKeyboardOverlayUsed,
					ClipsDescendants = true,
					TextInputType = hidePassword and password or passwordShown,
					ReturnKeyType = returnKeyType,
					NextSelectionDown = nextSelectionDown,
					NextSelectionLeft = nextSelectionLeft,
					NextSelectionRight = nextSelectionRight,
					NextSelectionUp = nextSelectionUp,
					SelectionImageObject = selectionImageObject,
					[Roact.Ref] = self.getPasswordTextBoxRef(),
					[Roact.Change.Text] = props.onChangeText,
					[Roact.Event.ReturnPressedFromOnScreenKeyboard] = props.onReturnPressedFromOnScreenKeyboard,
					[Roact.Event.Focused] = onFocused,
					[Roact.Event.FocusLost] = onFocusLost,
					[Roact.Event.MouseEnter] = onMouseEnter,
					[Roact.Event.MouseLeave] = onMouseLeave,
				}),
				UIPadding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, paddingY),
					PaddingBottom = UDim.new(0, paddingY),
					PaddingLeft = UDim.new(0, paddingX),
					PaddingRight = UDim.new(0, paddingX),
				}),
			}),
			Toggler = Roact.createElement("TextButton", {
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.new(0, y, 1, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Text = "",
				BackgroundTransparency = 1,
				SelectionImageObject = selectionImageObject,
				[Roact.Event.Activated] = self.onTogglerActivated,
			}, {
				ImageLabel = Roact.createElement(ImageSetLabel, {
					Size = UDim2.new(0, 16, 0, 16),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = if hidePassword
						then GetImageData("LuaApp/icons/actions_privacy_show") or "LuaApp/icons/actions_privacy_show"
						else GetImageData("LuaApp/icons/actions_edit_hide") or "LuaApp/icons/actions_edit_hide",
					ImageColor3 = p.Theme.IconDefault.Color,
					ImageTransparency = p.Theme.IconDefault.Transparency,
				}),
			}),
		})
	end)
end

PasswordBox = RoactRodux.connect(function(p, _)
	return { centralOverlay = p.CentralOverlay }
end)(PasswordBox)

if enableAndroidPasswordSuggestion then
	PasswordBox = RoactAppExperiment.connectBrowserTrackerLayer(
		{ FStringLuaMultiPageSignupIxpLayer },
		function(fStringLuaMultiPageSignupIxpLayers, _)
			local fStringLuaMultiPageSignupIxpLayer = fStringLuaMultiPageSignupIxpLayers[FStringLuaMultiPageSignupIxpLayer]
				or {}
			return {
				enablePasswordSuggestion = fStringLuaMultiPageSignupIxpLayer.enablePasswordSuggestion
					or FFlagAndroidPasswordSuggestionExperimentEnrollmentBypass
					or false,
			}
		end
	)(PasswordBox)
end

return PasswordBox