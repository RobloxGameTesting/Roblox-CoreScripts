local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local colors = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants.COLORS
local Constants = require(Modules.Settings.Pages.ShareGame.Constants)
local UserLib = require(CorePackages.Workspace.Packages.UserLib)
local constants = UserLib.Utils.Constants

local getRbxthumbWithTypeSizeAndOptions = require(CorePackages.Workspace.Packages.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions

local InviteAvatarThumbnailSize = Constants.InviteAvatarThumbnailSize

return function(props)
	local user = props.user
	local rbxthumb

	if user then
		local inviteAvatarThumbnailSize = constants.RbxThumbnailSizeToNumberSize[InviteAvatarThumbnailSize]
		rbxthumb = getRbxthumbWithTypeSizeAndOptions(
			user.id,
			Constants.InviteAvatarRbxthumbType,
			inviteAvatarThumbnailSize
		)
	end
	if not rbxthumb then
		rbxthumb = "rbxasset://textures/ui/LuaApp/graphic/ph-avatar-portrait.png"
	end

	return React.createElement("ImageLabel", {
		Size = props.size,
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		Image = rbxthumb,
		BorderSizePixel = 0,
		BackgroundColor3 = colors.FLINT,
		BackgroundTransparency = props.backgroundTransparency,
	}, {
		Corner = if props.square then nil else React.createElement("UICorner", {
			CornerRadius = UDim.new(0.5, 0),
		}),
	})
end