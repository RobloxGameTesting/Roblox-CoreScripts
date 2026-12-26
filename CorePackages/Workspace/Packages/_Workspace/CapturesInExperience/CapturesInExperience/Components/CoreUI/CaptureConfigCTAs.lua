local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Localization = require(parent.Localization)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useLocalization = Localization.Hooks.useLocalization
local useStyle = UIBlox.Core.Style.useStyle

local CapturesContext = require(Package.Context.CapturesContext)
local CapturesPolicy = require(Package.App.CapturesPolicy)
local OnOffButton = require(Package.Components.CoreUI.OnOffButton)
local VideoCaptureCTA = require(Package.Components.CoreUI.VideoCaptureCTA)

local useKeyboardEnabled = require(Package.Hooks.useKeyboardEnabled)

local udim = UDim.new(0, 8)

local keyOne = UserInputService:GetPlatform() == Enum.Platform.OSX and "Opt" or "Alt"

local function fn(props)
	local style = useStyle()
	local chromeEnabled = React.useContext(CapturesContext).chromeEnabled

	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(GuiService.PreferredTextSize)

	React.useEffect(function()
		local function onPreferredTextSizeChangedSignal()
			setState2(GuiService.PreferredTextSize)
		end
		local preferredTextSizeChangedConnection = GuiService:GetPropertyChangedSignal("PreferredTextSize")
			:Connect(onPreferredTextSizeChangedSignal)

		return function()
			preferredTextSizeChangedConnection:Disconnect()
		end
	end, {})

	local localization = useLocalization({
		capturesTitle = "Feature.Captures.Title.Captures",
		educationalText = "Feature.Captures.Label.EducationalText",
		hotkeyEducationalText = {
			"Feature.Captures.Label.HotkeyEducationalText",
			keyOne = keyOne,
			keyTwo = UserInputService:GetStringForKeyCode(Enum.KeyCode.One),
		},
	})

	local keyboardEnabled = useKeyboardEnabled()

	local educationalText = if keyboardEnabled then localization.hotkeyEducationalText else localization.educationalText

	local color = style.Theme.BackgroundDefault.Color
	local transparency = style.Theme.BackgroundDefault.Transparency

	local textDefaultColor = style.Theme.TextDefault.Color
	local font = style.Tokens.Typography.BodySmall.Font
	local textSize = style.Font.BaseSize * style.Font.CaptionBody.RelativeSize

	local textEmphasisColor = style.Theme.TextEmphasis.Color
	local titleLargeFont = style.Tokens.Typography.TitleLarge.Font
	local textSize2 = style.Font.BaseSize * style.Font.Header2.RelativeSize

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
		if props.onAbsoluteSizeChanged then
			props.onAbsoluteSizeChanged(guiObject.AbsoluteSize)
		end
	end, {})

	local result = React.useMemo(function()
		return GetTextSize(educationalText, textSize, font, Vector2.new(10000, 10000)).X
	end, { font, textSize, state2, educationalText })

	local x = state.X
	local flag = result < x - 224 - 24

	local yOffset = 20
	if not (flag or result < x - 24) then
		local y = GetTextSize(
			educationalText,
			textSize,
			font,
			Vector2.new(x - 24, 10000)
		).Y
		yOffset = y + 10
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = color,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		[React.Change.AbsoluteSize] = callback,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = udim }),

		UIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 12),
		}),

		Layout = if not chromeEnabled
			then React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			})
			else nil,

		CapturesToggleCTA = if not chromeEnabled
			then React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = color,
				BackgroundTransparency = transparency,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				Size = UDim2.fromScale(1, 0),
			}, {
				TextFrame = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0),
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Top,
					}),

					Title = React.createElement("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = normalizeFontFace(titleLargeFont),
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 30),
						Text = localization.capturesTitle,
						TextColor3 = textEmphasisColor,
						TextSize = textSize2,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					EducationalLabel = React.createElement("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = normalizeFontFace(font),
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, yOffset),
						Text = educationalText,
						TextColor3 = textDefaultColor,
						TextSize = textSize,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				}),

				CapturesToggleFrame = React.createElement("Frame", {
					AnchorPoint = if flag then Vector2.new(1, 0.5) else Vector2.new(1, 0),
					BackgroundTransparency = 1,
					Position = if flag then UDim2.fromScale(1, 0.5) else UDim2.new(1, 0, 0, -10),
					Size = UDim2.fromOffset(224, 44),
				}, {
					OnOffButton = React.createElement(OnOffButton, {
						height = 44,
						width = 224,
					}),
				}),
			})
			else nil,

		Space = if props.eligibleForVideoCapture and not chromeEnabled
			then React.createElement("Frame", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 0, 0, 20),
				LayoutOrder = 2,
			})
			else nil,

		VideoCaptureCTA = if props.eligibleForVideoCapture
			then React.createElement(VideoCaptureCTA, {
				closeSettingsMenu = props.closeSettingsMenu,
				LayoutOrder = 3,
			})
			else nil,
	})
end

fn = CapturesPolicy.connect(function(p)
	return { eligibleForVideoCapture = p.eligibleForVideoCapture() }
end)(fn)

return fn