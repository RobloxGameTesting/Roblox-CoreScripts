local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local SocialNetworksInEditProfileIXP = require(EditProfile.Flags.SocialNetworksInEditProfileIXP)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local callbackInputBox = config.Components.CallbackInputBox

local function EditSocialNetworksItem(props)
	local ref = React.useRef(nil)

	local style = useStyle()
	local font = style.Font
	local theme = style.Theme
	local product = font.BaseSize * font.Body.RelativeSize
	local screenSize = useScreenSize()

	local getExperimentVariant = SocialNetworksInEditProfileIXP.useGetExperimentVariant({ isExposureEnabled = true })

	local isVisibilityNoOne
	if getExperimentVariant then
		isVisibilityNoOne = getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityFirst
			and props.isVisibilityNoOne
	end

	local callback = React.useCallback(function()
		if UserInputService.OnScreenKeyboardVisible then
			if ref.current and ref.current:IsFocused() then
				local keyboardOffset = UserInputService.OnScreenKeyboardPosition.Y
					- (ref.current.AbsolutePosition.Y + ref.current.AbsoluteSize.Y)
				if keyboardOffset < 0 then
					props.setKeyboardOffset(keyboardOffset)
				else
					props.setKeyboardOffset(0)
				end
			end
		else
			props.setKeyboardOffset(0)
		end
	end, { screenSize, props.setKeyboardOffset })

	React.useEffect(function()
		local connections = {
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(callback),
			UserInputService:GetPropertyChangedSignal("OnScreenKeyboardSize"):Connect(callback),
		}

		if props.focusOn then
			task.spawn(function()
				if ref and ref.current then
					ref.current:captureFocus()
				end
			end)
		end

		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { callback })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.layoutOrder,
		Interactable = not isVisibilityNoOne,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 12),
		}),

		Padding = React.createElement("UIPadding", {
			PaddingTop = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityFirst
				then UDim.new(0, 12)
				else nil,

			PaddingBottom = if getExperimentVariant == SocialNetworksInEditProfileIXP.Variants.VisibilityLast
				then UDim.new(0, 12)
				else nil,
		}),

		NetworkLabel = React.createElement("TextLabel", {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
			Text = props.networkTitle,
			TextSize = product,
			TextColor3 = theme.TextDefault.Color,
			AutomaticSize = Enum.AutomaticSize.XY,
			RichText = true,
		}),

		InputBackground = React.createElement(ImageSetLabel, {
			Size = UDim2.new(1, 0, 0, product + 20),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Image = Images["component_assets/circle_21"],
			ImageColor3 = theme.UIMuted.Color,
			ImageTransparency = theme.UIMuted.Transparency,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 9, 9),
		}, {
			InputBorder = React.createElement(ImageSetLabel, {
				Size = UDim2.new(1, 0, 0, product + 20),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Image = Images["component_assets/circle_21_stroke_1"],
				ImageColor3 = theme.Divider.Color,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 9, 9),
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),

				TextBox = React.createElement(callbackInputBox, {
					captureFocusOnMount = props.focusOn,
					clearButtonDisabled = false,
					clearButtonSize = IconSize.Small,
					clearIcon = Images["icons/actions/edit/clear_small"],
					clearIconColor3 = theme.IconEmphasis.Color,
					clearIconTransparency = if isVisibilityNoOne then theme.PlaceHolder.Transparency else nil,
					initialInputText = props.initialText,
					inputBoxRef = ref,
					inputTextColor3 = theme.TextDefault.Color,
					inputTextSize = product,
					inputTextTransparency =
						if isVisibilityNoOne then theme.PlaceHolder.Transparency else theme.TextDefault.Transparency,
					inputTextXAlignment = Enum.TextXAlignment.Left,
					placeholderText = props.placeholderText,
					placeholderTextColor3 = theme.TextDefault.Color,
					placeholderTextTransparency = if isVisibilityNoOne then theme.PlaceHolder.Transparency else nil,
					textChangedCallback = props.textChanged,
				}),
			}),
		}),
	})
end

return EditSocialNetworksItem