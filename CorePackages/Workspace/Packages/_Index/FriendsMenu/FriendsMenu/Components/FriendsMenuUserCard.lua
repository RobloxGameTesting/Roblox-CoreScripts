local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent
local Context = FriendsMenu.Context

local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb
local FFlagFriendsMenuUseProfileFrameThumbnail = require(FriendsMenu.Flags.FFlagFriendsMenuUseProfileFrameThumbnail)

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Interactable = UIBlox.Core.Control.Interactable
local useStyle = UIBlox.Core.Style.useStyle

local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)
local Constants = require(FriendsMenu.Constants)
local SelectedUsersContext = require(Context.SelectedUsersContext)

local udim = UDim.new(1, 0)

local forwardRef = React.forwardRef(function(props, ref)
	local selectedUsers = React.useContext(SelectedUsersContext)

	local style = useStyle()
	local theme = style.Theme
	local font = style.Font

	local standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(
		props.userId,
		FFlagFriendsMenuUseProfileFrameThumbnail
	)

	local callback = React.useCallback(
		function()
			if props.onRemoved then
				props.onRemoved()
			end
			selectedUsers.removeFriend(props.userId, props.displayName)
		end,
		{
			props.userId,
			selectedUsers.removeFriend,
			props.onRemoved,
		}
	)

	return React.createElement(Interactable, {
		Size = UDim2.new(0, Constants.FRIEND_MENU_CARD_SIZE, 0, Constants.FRIEND_MENU_CARD_SIZE),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		[React.Event.Activated] = if props.unremovable then nil else callback,
		ref = ref,
	}, {
		AvatarContainer = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(60, 60),
			BackgroundTransparency = 1,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = udim }),
			Avatar = React.createElement(ImageSetLabel, {
				Size = UDim2.fromOffset(60, 60),
				BackgroundColor3 = theme.UIDefault.Color,
				Image = standardSizeAvatarHeadShotRbxthumb,
				ZIndex = 1,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = udim }),
			}),
			CloseButton = if props.unremovable
				then nil
				else React.createElement(ImageSetLabel, {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.fromOffset(16, 16),
					BackgroundTransparency = theme.SystemPrimaryDefault.Transparency,
					BackgroundColor3 = theme.SystemPrimaryDefault.Color,
					Image = Images["icons/navigation/close_small"],
					ImageColor3 = theme.SystemPrimaryContent.Color,
					ZIndex = 2,
				}, {
					UICorner = React.createElement("UICorner", { CornerRadius = udim }),
				}),
		}),
		DisplayName = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(Constants.FRIEND_MENU_CARD_SIZE, 0),
			BackgroundTransparency = 1,
			FontFace = normalizeFontFace(style.Tokens.Typography.CaptionSmall.Font),
			Text = props.displayName,
			TextColor3 = theme.TextDefault.Color,
			TextSize = font.BaseSize * font.Footer.RelativeSize,
			TextTransparency = theme.TextDefault.Transparency,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
	})
end)

return forwardRef