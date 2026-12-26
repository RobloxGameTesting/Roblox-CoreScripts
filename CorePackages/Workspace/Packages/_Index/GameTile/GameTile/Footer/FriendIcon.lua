local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local Roact = require(parent.Roact)
local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local AppChatConstants = require(parent.AppChat.Constants)
local UIBlox = require(parent.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local GetImageData = require(parent.RobloxAppAssets).GetImageData
local Colors = require(parent.Style).Colors

local FriendIcon = Roact.PureComponent:extend("FriendIcon")

FriendIcon.defaultProps = {
	layoutOrder = 0,
	maskColor = Colors.White,
	showBackground = true,
}

function FriendIcon:render()
	local user = self.props.user
	local dotSize = self.props.dotSize
	local itemSize = self.props.itemSize
	local layoutOrder = self.props.layoutOrder
	local showBackground = self.props.showBackground

	local maskColor = self.props.maskColor

	local flag = dotSize ~= nil

	local presenceIndicatorSizeKey = AppChatConstants:GetPresenceIndicatorSizeKey(dotSize)

	local rbxthumb
	local image
	if user then
		if flag then
			image = AppChatConstants.PresenceIndicatorImagesBySize[presenceIndicatorSizeKey][user.presence]
		end

		rbxthumb = getRbxthumbWithTypeSizeAndOptions(user.id, Constants.RbxthumbTypes.AvatarHeadShot, 48)
	end

	return Roact.createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(209, 209, 209),
		BackgroundTransparency = if showBackground then 0 else 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(0, itemSize, 0, itemSize),
	}, {
		Profile = Roact.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = GetImageData(rbxthumb) or rbxthumb,
			Size = UDim2.new(0, itemSize, 0, itemSize),
			ZIndex = 1,
		}),

		Mask = showBackground and Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "rbxasset://textures/ui/LuaApp/graphic/gr-avatar-frame-36x36.png",
			ImageColor3 = maskColor,
			Size = UDim2.new(0, itemSize, 0, itemSize),
			ZIndex = 2,
		}) or nil,

		Dot = showBackground and flag and Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = image,
			Position = UDim2.new(1, -dotSize, 1, -dotSize),
			Size = UDim2.new(0, dotSize, 0, dotSize),
			ZIndex = 3,
		}) or nil,
	})
end

return FriendIcon