local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local Roact = require(parent5.Roact)
local Cryo = require(parent5.Cryo)
local t = require(parent5.t)
local withStyle = require(parent4.Core.Style.withStyle)
local useStyleMetadata = require(parent4.Core.Style.useStyleMetadata)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local LoadableImage = require(parent4.App.Loading.LoadableImage)
local TileSelectionOverlay = require(parent.TileSelectionOverlay)
local TileUnselectedOverlay = require(parent.TileUnselectedOverlay)

local TileThumbnail = Roact.PureComponent:extend("TileThumbnail")

TileThumbnail.validateProps = t.strictInterface({
	hasRoundedCorners = t.optional(t.boolean),

	cornerRadius = t.optional(t.UDim),

	Image = t.optional(t.union(t.string, t.table)),

	imageSize = t.optional(t.UDim2),

	imageColor = t.optional(t.Color3),

	imageTransparency = t.optional(t.number),

	isSelected = t.optional(t.boolean),

	multiSelect = t.optional(t.boolean),

	overlayComponents = t.optional(t.table),

	backgroundImage = t.optional(t.union(t.string, t.table)),

	scaleType = t.optional(t.enum(Enum.ScaleType)),

	onThumbnailLoaded = t.optional(t.callback),

	hasSurfaceOverrides = t.optional(t.boolean),
})

TileThumbnail.defaultProps = {
	imageSize = UDim2.fromScale(1, 1),
	imageTransparency = 0,
	cornerRadius = UDim.new(0, 10),
	scaleType = Enum.ScaleType.Stretch,
}

function TileThumbnail:render()
	local hasRoundedCorners = self.props.hasRoundedCorners
	local image = self.props.Image
	local imageSize = self.props.imageSize
	local imageColor = self.props.imageColor
	local imageTransparency = self.props.imageTransparency
	local isSelected = self.props.isSelected
	local multiSelect = self.props.multiSelect
	local overlayComponents = self.props.overlayComponents
	local backgroundImage = self.props.backgroundImage
	local cornerRadius = self.props.cornerRadius
	local scaleType = self.props.scaleType

	local isTable = typeof(image) == "table"

	return withStyle(function(p)
		local theme = p.Theme
		local hasSurfaceOverrides = self.props.hasSurfaceOverrides
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			ImageContainer = Roact.createElement("Frame", {
				BackgroundColor3 = theme.PlaceHolder.Color,
				BackgroundTransparency = theme.PlaceHolder.Transparency,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0,
			}, {
				BackgroundImage = Roact.createElement(ImageSetComponent.Label, {
					Image = backgroundImage,
					ImageColor3 = if hasSurfaceOverrides
						then theme.BackgroundUIDefault.Color:Lerp(
							theme.PlayerBackgroundDefault.Color,
							theme.Overlay.Transparency
						)
						else nil,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,

					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ZIndex = 0,
				}, {
					ImageSetImage = isTable and Roact.createElement(ImageSetComponent.Label, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = image,
						ImageColor3 = imageColor or theme.UIEmphasis.Color,
						ImageTransparency = imageTransparency,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = imageSize,
						ScaleType = scaleType,
					}, {
						UICorner = hasRoundedCorners
							and Roact.createElement("UICorner", { CornerRadius = cornerRadius })
							or nil,
					}) or Roact.createElement(LoadableImage, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = theme.PlaceHolder.Color,
						BackgroundTransparency = 1,
						Image = image,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = imageSize,
						cornerRadius = hasRoundedCorners and cornerRadius or nil,
						showFailedStateWhenLoadingFailed = true,
						useShimmerAnimationWhileLoading = true,
						ScaleType = scaleType,
						onLoaded = self.props.onThumbnailLoaded,
					}),
					UICorner = hasRoundedCorners and Roact.createElement("UICorner", {
						CornerRadius = cornerRadius,
					})
						or nil,
				}),

				UICorner = hasRoundedCorners and Roact.createElement("UICorner", {
					CornerRadius = cornerRadius,
				}) or nil,
			}),

			ComponentsFrame = overlayComponents and Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 1,
			}, overlayComponents),

			SelectionOverlay = isSelected and Roact.createElement(TileSelectionOverlay, {
				ZIndex = 2,
				cornerRadius = hasRoundedCorners and cornerRadius or nil,
			}),

			UnselectedOverlay = multiSelect
				and not isSelected
				and Roact.createElement(TileUnselectedOverlay, { ZIndex = 2 }),
		})
	end)
end

local function TileThumbnailFunctionalWrapper(props)
	local styleMetadata = useStyleMetadata()

	return Roact.createElement(
		TileThumbnail,
		Cryo.Dictionary.join(props, {
			hasSurfaceOverrides = if styleMetadata then styleMetadata.HasSurfaceOverrides else false,
		})
	)
end

return TileThumbnailFunctionalWrapper