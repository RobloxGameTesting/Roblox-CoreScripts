local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent

local React = require(parent.React)
local getRbxthumbWithTypeSizeAndOptions = require(parent.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions
local UserLib = require(parent.UserLib)
local FFlagFriendsMenuUseProfileFrameThumbnail = require(FriendsMenu.Flags.FFlagFriendsMenuUseProfileFrameThumbnail)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local userModel = require(parent.UserLib).Models.UserModel
local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local IconSize = UIBlox.App.Constant.IconSize
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle

local Constants = UserLib.Utils.Constants

local Size150x150 = Constants.RbxThumbnailSizes.Size150x150
local AvatarHeadShot = Constants.RbxthumbTypes.AvatarHeadShot

local byOnline = {
	[userModel.PresenceType.ONLINE] = {
		Image = "component_assets/circle_16",
		Color = Color3.fromRGB(0, 180, 109),
		Size = UDim2.new(0, 12, 0, 12),
	},
	[userModel.PresenceType.IN_GAME] = { Image = "icons/menu/games_small" },
	[userModel.PresenceType.IN_STUDIO] = { Image = "icons/logo/studiologo_small" },
}

local function FriendThumbnail(props)
	local friend = props.friend
	assert(friend, "friend should be non-nil. Silence type checker.")
	local style = useStyle()

	local rbxthumb = React.useMemo(function()
		local rbxthumb
		if friend then
			local size150x150 = Constants.RbxThumbnailSizeToNumberSize[Size150x150]
			rbxthumb = getRbxthumbWithTypeSizeAndOptions(
				friend.id,
				AvatarHeadShot,
				size150x150,
				nil,
				nil,
				FFlagFriendsMenuUseProfileFrameThumbnail
			)
		end
		if not rbxthumb then
			rbxthumb = "rbxasset://textures/ui/LuaApp/graphic/ph-avatar-portrait.png"
		end
		return rbxthumb
	end, { friend })

	local playerBackgroundDefault = style.Theme.PlayerBackgroundDefault
	local guiObject
	if friend.presence ~= userModel.PresenceType.OFFLINE then
		guiObject = byOnline[userModel.PresenceType.ONLINE]
	end

	return React.createElement("Frame", {
		Size = props.size,
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		BackgroundTransparency = 1,
	}, {
		Background = playerBackgroundDefault and React.createElement("Frame", {
			Size = props.size,
			Position = props.position,
			AnchorPoint = props.anchorPoint,
			BackgroundColor3 = style.Theme.UIDefault.Color,
			BackgroundTransparency = style.Theme.UIDefault.Transparency,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		}),
		Thumbnail = props.isFetchingFriends and React.createElement(Skeleton, {
			Size = UDim2.new(1, 0, 1, 0),
			radius = Radius.Circle,
		}) or React.createElement(ImageSetLabel, {
			Size = props.size,
			Position = props.position,
			AnchorPoint = props.anchorPoint,
			Image = rbxthumb,
			BorderSizePixel = 0,
			BackgroundColor3 = style and style.Theme.UIDefault.Color,
			BackgroundTransparency = if playerBackgroundDefault then 1 else style.Theme.UIDefault.Transparency,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		}),
		PresenceIcon = guiObject and not props.isFetchingFriends and React.createElement(ImageSetLabel, {
			Image = Images[guiObject.Image],
			BackgroundTransparency = 0,
			BackgroundColor3 = props.isHoverRow and style.Theme.BackgroundOnHover.Color
				or style.Theme.BackgroundDefault.Color,
			ImageColor3 = guiObject.Color,
			Position = UDim2.new(1, -1, 1, -1),
			AnchorPoint = Vector2.new(1, 1),
			Size = guiObject.Size or UDim2.new(0, IconSize.Small, 0, IconSize.Small),
			ZIndex = 2,
		}, {
			Border = React.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = style.Theme.BackgroundDefault.Color,
				Transparency = style.Theme.BackgroundDefault.Transparency,
				Thickness = 3,
			}),
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		}) or nil,
	})
end

return FriendThumbnail