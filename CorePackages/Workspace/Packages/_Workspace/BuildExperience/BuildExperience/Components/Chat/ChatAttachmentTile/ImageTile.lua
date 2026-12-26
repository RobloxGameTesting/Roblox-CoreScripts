local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ChatAttachmentTile = require(script.Parent.ChatAttachmentTile)
local TileAspectRatio = require(script.Parent.TileAspectRatio)

local Image = Foundation.Image

local function ImageTile(props)
	local testId = props.testId or "ImageTile"

	return React.createElement(ChatAttachmentTile, {
		aspectRatio = if props.imageAspectRatio ~= nil
			then TileAspectRatio.fit(props.imageAspectRatio)
			else TileAspectRatio.Square,
		isMedia = true,
		tile = props,
		testId = testId,
	}, {
		Content = React.createElement(Image, {
			ImageContent = props.image,
			ScaleType = Enum.ScaleType.Crop,
			tag = "size-full radius-medium",
			testId = `{testId}.Image`,
		}),
	})
end

return ImageTile