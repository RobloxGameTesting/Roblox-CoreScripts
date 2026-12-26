local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local MediaGalleryTypes = require(script.Parent.MediaGalleryTypes)

local udim = UDim2.fromScale(0.4, 0.512)
local udim_2 = UDim2.fromScale(0.25, 0.33)

local v = {
	numItemsShown = 3.5,
	itemAspectRatio = 16 / 9,
	itemPadding = 16,
	borderRadius = UDim.new(0, 8),
}

local function MediaGalleryCarousel(p)
	local joined = Cryo.Dictionary.join(v, p)
	local state, setState = React.useState(Vector2.zero)

	local callback = React.useCallback(function(guiObject)
		local product = joined.itemPadding * (joined.numItemsShown - 1)

		local x = (guiObject.AbsoluteSize.X - product) / joined.numItemsShown

		setState(Vector2.new(x, x / joined.itemAspectRatio))
	end, { joined.itemAspectRatio, joined.numItemsShown })

	local callback2 = React.useCallback(
		function(key)
			if joined.onVideoPlayActivated and joined.items[key].isYouTubeVideo then
				return joined.onVideoPlayActivated(key)
			end

			if joined.onPreviewActivated then
				return joined.onPreviewActivated(key)
			end
		end,
		{
			joined.items,
			joined.onVideoPlayActivated,
			joined.onPreviewActivated,
		}
	)

	local children = {}
	for layoutOrder, item in joined.items do
		children["Item" .. layoutOrder] = React.createElement("ImageButton", {
			LayoutOrder = layoutOrder,
			Size = UDim2.fromOffset(state.X, state.Y),
			Image = item.imageId,
			ScaleType = Enum.ScaleType.Crop,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			[React.Event.Activated] = function()
				callback2(layoutOrder)
			end,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = joined.borderRadius }),
			PlayButton = if item.isYouTubeVideo
				then React.createElement(Button, {
					buttonType = ButtonType.PrimaryContextual,
					size = udim,
					anchorPoint = Vector2.new(0.5, 0.5),
					position = UDim2.fromScale(0.5, 0.5),
					onActivated = function()
						callback2(layoutOrder)
					end,
				})
				else nil,

			PlayIcon = if item.isYouTubeVideo
				then React.createElement(ImageSetLabel, {
					Size = udim_2,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Image = Images["icons/common/play"],
					BackgroundTransparency = 1,
					ZIndex = 2,
				})
				else nil,
		})
	end

	return React.createElement("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		ScrollBarImageTransparency = 1,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ClipsDescendants = false,
		[React.Change.AbsoluteSize] = callback,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, joined.itemPadding),
		}),

		Items = React.createElement(React.Fragment, {}, children),
	})
end

return MediaGalleryCarousel