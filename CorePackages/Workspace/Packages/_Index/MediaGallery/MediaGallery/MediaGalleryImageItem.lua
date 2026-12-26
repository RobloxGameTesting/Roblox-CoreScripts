local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local IconButton = Foundation.IconButton
local InputSize = Foundation.Enums.InputSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local Image = Foundation.Image

local MediaGalleryTypes = require(MediaGallery.MediaGalleryTypes)

local getImageUri = require(MediaGallery.getImageUri)

local function MediaGalleryImageItem(props)
	local tokens = useTokens()

	local imageId = props.imageId
	if props.isYouTubeVideo and (imageId == nil or imageId == "") and props.videoHash then
		imageId = string.format("https://img.youtube.com/vi/%s/hqdefault.jpg", props.videoHash)
	end
	local udim = UDim.new(0, props.cornerRadius or tokens.Radius.Medium)

	React.useEffect(function()
		if imageId then
			task.spawn(function()
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.Image = getImageUri(imageId)
				game:GetService("ContentProvider"):PreloadAsync({ imageLabel })
				imageLabel:Destroy()
			end)
		end
	end, { imageId })

	local callback = React.useCallback(function(assetFetchStatus)
		if props.onMediaResolved then
			props.onMediaResolved(assetFetchStatus == Enum.AssetFetchStatus.Success)
		end
	end, { props.onMediaResolved })

	local onActivated = React.useCallback(function()
		if not props.onYouTubeVideoPlay then
			return
		end

		props.onYouTubeVideoPlay({
			index = props.itemIndex,
			imageId = imageId,
			videoHash = props.videoHash or "",
			videoTitle = props.videoTitle,
		})
	end, { props.videoHash, props.videoTitle, imageId, props.onYouTubeVideoPlay, props.itemIndex })

	return React.createElement("Frame", {
		LayoutOrder = props.itemIndex,
		Size = props.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		Image = React.createElement(Image, {
			cornerRadius = udim,
			Size = UDim2.fromScale(1, 1),
			Image = getImageUri(imageId),
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1,
			onLoaded = if props.onMediaResolved then callback else nil,
		}),

		GradientOverlay = if props.showGradient ~= false and props.gradientOverlayHeight
			then React.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, props.gradientOverlayHeight),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0.2),
					}),
				}),
				UICorner = React.createElement("UICorner", { CornerRadius = udim }),
			})
			else nil,

		PlayButton = if props.isYouTubeVideo
			then React.createElement(IconButton, {
				icon = { name = Foundation.Enums.IconName.PlayLarge },
				size = InputSize.Large,
				variant = ButtonVariant.OverMedia,
				isCircular = true,
				onActivated = onActivated,
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -tokens.Size.Size_500, 1, -tokens.Size.Size_500),
				ZIndex = 3,
			})
			else nil,

		ItemOverlay = if props.overlay
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 5,
			}, { Overlay = props.overlay })
			else nil,
	})
end

return React.memo(MediaGalleryImageItem)