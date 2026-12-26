local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Image = require(Foundation.Components.Image)

local MediaAspectRatio = require(Foundation.Enums.MediaAspectRatio)

local MediaOrientation = require(Foundation.Enums.MediaOrientation)

local Types = require(Foundation.Components.Types)

local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local byAspectRatio = {
	[MediaAspectRatio.Ratio1x1] = 1,
	[MediaAspectRatio.Ratio5x4] = 1.25,
	[MediaAspectRatio.Ratio4x3] = 4 / 3,
	[MediaAspectRatio.Ratio3x2] = 1.5,
	[MediaAspectRatio.Ratio16x9] = 16 / 9,
	[MediaAspectRatio.Ratio2x1] = 2,
}

local v = {
	aspectRatio = MediaAspectRatio.Ratio1x1,
	orientation = MediaOrientation.Landscape,
	testId = "--foundation-media",
}

local function Media(p)
	local result = withDefaults(p, v)

	local aspectRatio = React.useMemo(function()
		local entry = byAspectRatio[result.aspectRatio]

		local aspectRatio = if result.orientation == MediaOrientation.Portrait then 1 / entry else entry
		return {
			AspectRatio = aspectRatio,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Width,
		}
	end, { result.aspectRatio, result.orientation })

	local content = result.content
	local source = if content and content.type == "Image" then content.source else nil

	return React.createElement(
		Image,
		withCommonProps(result, {
			Image = source,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 0),
			aspectRatio = aspectRatio,
		})
	)
end

return React.memo(Media)