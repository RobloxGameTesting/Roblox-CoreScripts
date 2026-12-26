local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local LoadableImage = UIBlox.App.Loading.LoadableImage

local function SduiTileInsetImage(props)
	local cardCornerRadius = if props.isContained then props.cardCornerRadius else 0

	return React.createElement("Frame", {
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
		Size = UDim2.new(1, 0, 1, cardCornerRadius),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		BackgroundColor3 = if props.backgroundStyle then props.backgroundStyle.Color3 else nil,
		BackgroundTransparency = if props.backgroundStyle then props.backgroundStyle.Transparency else 1,
		ZIndex = -3,
	}, {
		UICorner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, props.cardCornerRadius),
		}),
		ThumbnailFrame = React.createElement("Frame", {
			Size = UDim2.new(1, props.imagePadding * -2, 1, props.imagePadding * -2 - cardCornerRadius),
			Position = UDim2.fromOffset(props.imagePadding, props.imagePadding),
			BackgroundTransparency = 1,
		}, {
			Thumbnail = if props.imageComponent
				then props.imageComponent
				elseif props.image then React.createElement(LoadableImage, {
					BackgroundTransparency = 1,
					Image = props.image,
					Size = UDim2.new(1, 0, 1, 0),
					cornerRadius = UDim.new(0, props.imageCornerRadius),
					showFailedStateWhenLoadingFailed = true,
					useShimmerAnimationWhileLoading = true,
				})
				else nil,
		}),
	})
end

return React.memo(SduiTileInsetImage)