local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local CapturesCommon = require(parent2.CapturesCommon)
local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local Types = require(parent.Types)

local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Image = Foundation.Image
local View = Foundation.View

local getContentFromObject = CapturesCommon.Utils.getContentFromObject

local function renderThumbnailSlot(slotCapture, thumbnail, flag: boolean)
	return React.createElement(View, {
		scale = thumbnail.scale,

		ZIndex = if flag then 2 else 1,
		tag = "position-center-center anchor-center-center size-full",
	}, {
		Thumbnail = React.createElement(Image, {
			ImageContent = if slotCapture then getContentFromObject(slotCapture) else nil,
			imageStyle = thumbnail.style,
			ScaleType = Enum.ScaleType.Crop,
			tag = "position-center-center anchor-center-center size-600-600 radius-small",
		}),
	})
end

local function GalleryButtonContentView(props)
	return React.createElement(
		View,
		{ tag = "size-1000-1000" },
		{
			GalleryThumbnail1 = renderThumbnailSlot(props.slotCaptures[1], props.thumbnails[1], props.activeSlot == 1),
			GalleryThumbnail2 = renderThumbnailSlot(props.slotCaptures[2], props.thumbnails[2], props.activeSlot == 2),
			GalleryIcon = React.createElement(View, {
				scale = props.iconScale,
				tag = "position-center-center anchor-center-center size-full",
			}, {
				Icon = React.createElement(Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					name = IconName.ImageStacked,
					size = IconSize.Large,
					style = props.iconStyle,
				}),
			}),
		}
	)
end

return GalleryButtonContentView