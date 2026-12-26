local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)

local Roact = dependencies.Roact
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local SocialLibraries = dependencies.SocialLibraries

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local IconSize = UIBlox.App.Constant.IconSize
local CallbackInputBox = SocialLibraries.Components.CallbackInputBox
local Images = UIBlox.App.ImageSet.Images
local TextKeys = require(ContactImporter.Common.TextKeys)
local useStyle = dependencies.useStyle

local useLocalization = dependencies.useLocalization

local iconscommonsearch = Images["icons/common/search"]
local iconsactionseditclear_small = Images["icons/actions/edit/clear_small"]

function ContactsListSearchBar(props)
	local localization = useLocalization({ searchContacts = TextKeys.SEARCH_CONTACTS })
	local style = useStyle()

	local state, focusChangedCallback = React.useState(false)

	return Roact.createElement("Frame", {
		BackgroundTransparency = style.Theme.BackgroundMuted.Transparency,
		BorderSizePixel = 0,
		BackgroundColor3 = style.Theme.BackgroundMuted.Color,
		Size = UDim2.new(1, 0, 0, props.height),
		LayoutOrder = props.layoutOrder,
	}, {
		layout = Roact.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
		}),
		BorderRadius = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Border = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = if state then style.Theme.SecondaryOnHover.Color else style.Theme.Divider.Color,
			Transparency = if state then style.Theme.SecondaryOnHover.Transparency else style.Theme.Divider.Transparency,
			Thickness = 1,
		}),
		padding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 13),
			PaddingRight = UDim.new(0, 13),
		}),
		icon = Roact.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, IconSize.Small, 0, IconSize.Small),
			Image = iconscommonsearch,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			LayoutOrder = 1,
		}),
		searchBarWrapper = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(1, -IconSize.Small, 0, props.height),
		}, {
			searchBar = Roact.createElement(CallbackInputBox, {
				clearIcon = iconsactionseditclear_small,
				clearIconColor3 = style.Theme.IconEmphasis.Color,
				clearIconTransparency = style.Theme.IconEmphasis.Transparency,
				clearButtonSize = IconSize.Small,
				clearButtonDisabled = false,
				focusChangedCallback = focusChangedCallback,
				inputTextColor3 = style.Theme.TextEmphasis.Color,
				inputTextTransparency = style.Theme.TextEmphasis.Transparency,
				placeholderText = localization.searchContacts,
				placeholderTextColor3 = style.Theme.TextMuted.Color,
				placeholderTextTransparency = style.Theme.TextMuted.Transparency,
				inputTextXAlignment = Enum.TextXAlignment.Left,
				textChangedCallback = props.textChangeCallback,
			}),
		}),
	})
end

return ContactsListSearchBar