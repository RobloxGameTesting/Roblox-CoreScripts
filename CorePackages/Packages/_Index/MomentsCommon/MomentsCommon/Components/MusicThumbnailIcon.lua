local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local getRbxThumb = Foundation.Utility.getRbxThumb

local useImageLoadingState = require(MomentsCommon.Hooks.useImageLoadingState)

local MusicThumbnailIconSize = require(MomentsCommon.Enums.MusicThumbnailIconSize)

local bySize = {
	[MusicThumbnailIconSize.Small] = 24,
	[MusicThumbnailIconSize.Large] = 40,
}

local bySize2 = {
	[MusicThumbnailIconSize.Small] = 2,
	[MusicThumbnailIconSize.Large] = 4,
}

local function MusicThumbnailIcon(p)
	local rbxThumb = getRbxThumb(Foundation.Enums.ThumbnailType.Asset, p.assetId)
	local imageLoadingState = useImageLoadingState(rbxThumb)
	local entry = bySize[p.size]

	if imageLoadingState then
		return React.createElement(Image, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			cornerRadius = UDim.new(0, bySize2[p.size]),
			Image = rbxThumb,
			LayoutOrder = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(entry, entry),
		})
	end
	return React.createElement(Skeleton, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		LayoutOrder = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(entry, entry),
	})
end

return MusicThumbnailIcon