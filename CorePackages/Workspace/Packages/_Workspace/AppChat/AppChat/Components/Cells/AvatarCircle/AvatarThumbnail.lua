local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local LoadableImage = UIBlox.App.Loading.LoadableImage

local function AvatarThumbnail(props)
	return React.createElement(LoadableImage, {
		Size = UDim2.fromScale(1, 1),
		Image = props.thumbnail,
		useShimmerAnimationWhileLoading = true,
		showFailedStateWhenLoadingFailed = true,
		cornerRadius = props.cornerRadius,
	})
end

return AvatarThumbnail