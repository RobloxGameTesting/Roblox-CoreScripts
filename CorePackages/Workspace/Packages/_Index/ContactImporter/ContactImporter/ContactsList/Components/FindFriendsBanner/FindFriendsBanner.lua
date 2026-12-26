local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local useLocalization = dependencies.useLocalization
local useStyle = dependencies.useStyle
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local IconSize = UIBlox.App.Constant.IconSize
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local TextKeys = require(ContactImporter.Common.TextKeys)

local iconsgraphiccontacts_large = Images["icons/graphic/contacts_large"]

local function FindFriendsBanner(props)
	local openAmpUpsell = props.openAmpUpsell
	local flag = not props.showMatchedContacts
	local v = if flag then 122 else 0
	local isUserInGreenFindFriendsButtonExperiment = props.isUserInGreenFindFriendsButtonExperiment

	local localization = useLocalization({
		findFriendsButton = TextKeys.CONTACTS_FIND_FRIENDS_BUTTON,
		findFriendsDescription = TextKeys.CONTACTS_FIND_FRIENDS_DESCRIPTION,
		findFriendsDescriptionPV = TextKeys.CONTACTS_FIND_FRIENDS_DESCRIPTION_PV,
	})
	local style = useStyle()

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 48),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),

		ImageIcon = React.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.new(0, IconSize.Large, 0, IconSize.Large),
			ScaleType = Enum.ScaleType.Fit,
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Image = iconsgraphiccontacts_large,
			ImageTransparency = style.Theme.SystemPrimaryDefault.Transparency,
		}),

		TextFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -(v + 48 + 12), 0, 48),
			LayoutOrder = 2,
		}, {
			textLayout = React.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),

			Description = React.createElement(StyledTextLabel, {
				text = if flag then localization.findFriendsDescription else localization.findFriendsDescriptionPV,
				fontStyle = style.Font.CaptionBody,
				colorStyle = style.Theme.TextDefault,
				size = UDim2.new(1, 0, 1, 0),
				lineHeight = 1,
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
			}),
		}),
		ButtonFrame = if flag
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 110, 0, 48),
				AnchorPoint = Vector2.new(1, 0.5),
				LayoutOrder = 3,
			}, {
				ButtonLayout = React.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),

				FindFriendsButton = React.createElement(Button, {
					buttonType = if isUserInGreenFindFriendsButtonExperiment
						then ButtonType.PrimaryContextual
						else ButtonType.PrimarySystem,
					standardSize = StandardButtonSize.XSmall,
					fitContent = false,
					text = localization.findFriendsButton,
					onActivated = openAmpUpsell,
				}),
			})
			else nil,
	})
end

return FindFriendsBanner