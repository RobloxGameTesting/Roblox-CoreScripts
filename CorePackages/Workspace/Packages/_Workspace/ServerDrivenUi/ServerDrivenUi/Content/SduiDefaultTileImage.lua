local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local LoadableImage = UIBlox.App.Loading.LoadableImage

local function SduiDefaultTileImage(props)
	return React.createElement(LoadableImage, {
		BackgroundColor3 = props.thumbnailBackgroundStyle and props.thumbnailBackgroundStyle.Color3 or nil,
		BackgroundTransparency = props.thumbnailBackgroundStyle and props.thumbnailBackgroundStyle.Transparency or 1,
		Image = props.image,
		Size = UDim2.new(1, 0, 1, if props.isContained then props.cardCornerRadius else 0),
		cornerRadius = UDim.new(0, props.cardCornerRadius),
		showFailedStateWhenLoadingFailed = true,
		useShimmerAnimationWhileLoading = true,
		ZIndex = -2,
		ScaleType = if props.isContained then Enum.ScaleType.Tile else nil,
		TileSize = if props.isContained then UDim2.new(1, 0, 1, -props.cardCornerRadius) else nil,
	})
end

return SduiDefaultTileImage