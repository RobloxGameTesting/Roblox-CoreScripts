local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local LocalizationHelper = require(parent.NotificationsCommon).LocalizationHelper
local Debounce = require(parent.NotificationsCommon).Debounce
local SharedFlags = require(parent.SharedFlags)
local Foundation = require(parent.Foundation)
local useCursor = Foundation.Hooks.useCursor
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local GetFFlagEnableFriendsListSearchNormalizationErrorFix = SharedFlags.GetFFlagEnableFriendsListSearchNormalizationErrorFix

local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local Images = UIBlox.App.ImageSet.Images
local getLocalizedStrings = LocalizationHelper.getLocalizedStrings

local FriendsListContext = require(FriendsMenu.Context.FriendsListContext)

local iconsmenusearch = Images["icons/menu/search"]
local iconsactionseditclear = Images["icons/actions/edit/clear"]
local size_200 = 8
local size_150 = 6
local size_400 = 18
local size_100 = 4
local size_600 = 24
local fontSize_300 = 16
local sum = size_400 + size_600 + size_100
local small = 4

local v = { searchPlaceHolder = "Feature.SettingsHub.Label.SearchForFriendsPlaceholder.FriendsRename" }

local function fn(props, p)
	local style = useStyle()
	local tokens = useTokens()
	local friendsList = React.useContext(FriendsListContext)
	local localizedStrings = getLocalizedStrings(v)
	local ref = React.useRef(nil)

	if tokens then
		size_200 = tokens.Size.Size_200
		size_150 = tokens.Size.Size_150
		size_400 = tokens.Size.Size_400
		size_600 = tokens.Size.Size_600
		size_100 = tokens.Size.Size_100
		fontSize_300 = tokens.FontSize.FontSize_300
		small = tokens.Radius.Small
		sum = size_400 + size_600 + size_100
	end

	local selectionImageObject = useCursor(Foundation.Enums.CursorType.RoundedRect)

	if p then
		ref = p
	end

	local searchFriendsString = friendsList.searchFriendsString
	local searchFriends = friendsList.searchFriends
	local flag = #searchFriendsString > 0

	local v2 = if GetFFlagEnableFriendsListSearchNormalizationErrorFix()
		then React.useCallback(
			Debounce(function(guiObject)
				searchFriends(guiObject.Text:lower())
			end, 0.5),
			{ searchFriends }
		)
		else function(guiObject)
			searchFriends(guiObject.Text)
		end

	React.useEffect(function()
		if ref.current and props.focusElement then
			ref.current:CaptureFocus()
		end
	end, { ref.current })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Size = props.size,
		LayoutOrder = props.layoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, size_100),
		}),
		UIStroke = React.createElement("UIStroke", {
			Thickness = 1,
			Color = style.Theme.UIDefault.Color,
			Transparency = style.Theme.UIDefault.Transparency,
		}),
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, small) }),
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, size_200),
			PaddingRight = UDim.new(0, size_200),
			PaddingTop = UDim.new(0, size_150),
			PaddingBottom = UDim.new(0, size_150),
		}),
		SearchIcon = React.createElement(ImageSetLabel, {
			LayoutOrder = 0,
			Size = UDim2.fromOffset(size_400, size_400),
			BackgroundTransparency = 1,
			Image = iconsmenusearch,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			ImageTransparency = style.Theme.IconEmphasis.Transparency,
		}),
		SearchField = React.createElement("TextBox", {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, sum * -1, 1, 0),
			ClearTextOnFocus = false,
			PlaceholderColor3 = style.Theme.TextDefault.Color,
			PlaceholderText = localizedStrings.searchPlaceHolder,
			Text = searchFriendsString,
			TextColor3 = style.Theme.TextDefault.Color,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = fontSize_300,
			FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
			ref = ref,
			[React.Event.Focused] = props.onFocus,
			[React.Change.Text] = v2,
			SelectionImageObject = selectionImageObject,
		}),
		ClearButton = flag and React.createElement(ImageSetButton, {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(0, size_600, 0, size_600),
			Image = iconsactionseditclear,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			ImageTransparency = style.Theme.IconEmphasis.Transparency,
			[React.Event.Activated] = function()
				searchFriends("")
			end,
			SelectionImageObject = selectionImageObject,
		}) or nil,
	})
end
return (React.memo(React.forwardRef(fn)))