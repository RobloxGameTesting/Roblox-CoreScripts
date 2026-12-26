local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local callbackInputBox = config.Components.CallbackInputBox

local React = require(parent.React)
local RoactAppExperiment = require(parent.RoactAppExperiment)
local Dash = require(parent.Dash)
local UIBlox = require(parent.UIBlox)
local IconSize = UIBlox.App.Constant.IconSize

local TextButton = UIBlox.App.Button.TextButton
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle

local Foundation = require(parent.Foundation)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local Icon = Foundation.Icon
local Enums = Foundation.Enums
local GetTextSize = require(parent.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local iconsactionseditclear_small = Images["icons/actions/edit/clear_small"]

local FFlagDisableAutocorrectSocialUserSearch = require(parent.SharedFlags).FFlagDisableAutocorrectSocialUserSearch
local FFlagLuaAppLogSocialUserSearchUXExposure = require(parent.SharedFlags).FFlagLuaAppLogSocialUserSearchUXExposure

local defineFastString = game:DefineFastString("DisableAutocorrectExperimentLayer", "Social.UserSearchUX")

local v = {
	cancelText = "Cancel",
	searchPlaceholderText = "Text",
	initialInputText = nil,
	LayoutOrder = 1,
	isDisabled = false,
	captureFocusOnMount = false,
	cancelCallback = nil,
	textChangedCallback = nil,

	focusChangedCallback = function() end,
}

return function(options)
	local userExperiment = if FFlagDisableAutocorrectSocialUserSearch
		then RoactAppExperiment.useUserExperiment({ defineFastString }, function(dict)
			local v = dict[defineFastString] or {}
			return v.disableAutocorrectSocialUserSearch
		end, not FFlagLuaAppLogSocialUserSearchUXExposure)
		else nil

	local joined = Dash.join(v, options or {})
	local style = useStyle()
	local hasThemeBackground = useThemeBackground() ~= nil
	local ref = React.useRef(nil)
	local color, setColor = React.useState(nil)
	local transparency, setTransparency = React.useState(nil)

	React.useEffect(function()
		if joined.onSelectCallback then
			joined.onSelectCallback()
		end
		if joined.resetOnMount then
			joined.resetOnMount()
		end
	end, {})

	local header2 = style.Font.Header2
	local product = style.Font.BaseSize * header2.RelativeSize
	local x = GetTextSize(
		joined.cancelText,
		product,
		style.Tokens.Typography.TitleLarge.Font,
		Vector2.new(10000, 10000)
	).X

	local udim = UDim.new(0, 4)

	local udim_2 = if joined.isDisabled then UDim2.new(1, 0, 1, 0) else UDim2.new(1, -x - 12, 1, 0)

	local body = style.Font.Body
	local product2 = style.Font.BaseSize * body.RelativeSize

	local function focusChangedCallback(p, p2)
		if joined.focusChangedCallback then
			joined.focusChangedCallback(p, p2)
		end
		if p then
			setColor(style.Theme.SecondaryOnHover.Color)
			setTransparency(style.Theme.SecondaryOnHover.Transparency)
		else
			setColor(style.Theme.Divider.Color)
			setTransparency(style.Theme.Divider.Transparency)
		end
	end

	return React.createElement("Frame", {
		BackgroundTransparency = if hasThemeBackground then 1 else style.Theme.BackgroundDefault.Transparency,
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		LayoutOrder = joined.LayoutOrder,
	}, {
		Layout = React.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = udim,
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
		}),
		CancelTextButton = if joined.isDisabled
			then nil
			else joined.cancelCallback and React.createElement(TextButton, {
				text = joined.cancelText,
				layoutOrder = 2,
				onActivated = joined.cancelCallback,
			}),
		FilterBoxBackground = React.createElement(ImageSetLabel, {
			Size = udim_2,
			BackgroundColor3 = style.Theme.UIMuted.Color,
			BackgroundTransparency = style.Theme.UIMuted.Transparency,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			UIStroke = React.createElement("UIStroke", {
				Color = color or style.Theme.Divider.Color,
				Transparency = transparency or style.Theme.Divider.Transparency,
				Thickness = 1,
			}),
			UIListLayout = React.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			SearchIcon = React.createElement(Icon, {
				name = Enums.IconName.MagnifyingGlass,
				size = Enums.IconSize.Medium,
			}),
			FilterBoxContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -28, 1, 0),
				LayoutOrder = 2,
			}, {
				filterBox = if joined.isDisabled
					then React.createElement("TextLabel", {
						Text = joined.searchPlaceholderText,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						TextSize = product2,
						FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
						TextColor3 = style.Theme.TextDefault.Color,
						TextTransparency = style.Theme.TextMuted.Transparency,
					})
					else React.createElement(callbackInputBox, {
						initialInputText = joined.initialInputText,
						inputTextColor3 = style.Theme.TextEmphasis.Color,
						inputTextFont = body.Font,
						inputTextSize = product2,
						inputTextTransparency = style.Theme.TextEmphasis.Transparency,
						inputTextXAlignment = Enum.TextXAlignment.Left,
						textInputType = if FFlagDisableAutocorrectSocialUserSearch and userExperiment
							then Enum.TextInputType.NoSuggestions
							else nil,

						returnKeyType = if FFlagDisableAutocorrectSocialUserSearch and userExperiment
							then Enum.ReturnKeyType.Search
							else nil,

						placeholderText = joined.searchPlaceholderText,
						placeholderTextColor3 = style.Theme.TextDefault.Color,
						placeholderTextTransparency = style.Theme.TextMuted.Transparency,

						captureFocusOnMount = joined.captureFocusOnMount,
						clearButtonDisabled = false,

						clearIcon = iconsactionseditclear_small,
						clearIconColor3 = style.Theme.IconEmphasis.Color,
						clearIconTransparency = style.Theme.IconEmphasis.Transparency,
						clearButtonSize = IconSize.Small,

						textChangedCallback = joined.textChangedCallback,
						onSelectCallback = joined.onSelectCallback,
						focusChangedCallback = focusChangedCallback,
						returnPressedFromOnScreenKeyboardCallback = joined.returnPressedFromOnScreenKeyboardCallback,

						inputBoxRef = ref,
					}),
			}),
		}),
	})
end