local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Image = Foundation.Image

local useExperienceBannerImage = require(script.Parent.Parent.useExperienceBannerImage)
local useGameInfo = require(script.Parent.Parent.useGameInfo)

local function ExperienceDetailsBannerImageSkeleton()
	return React.createElement(View, { tag = "size-full bg-surface-100" })
end

local function ExperienceDetailsBannerImageError(props)
	local gameInfo = useGameInfo(props.universeId)
	local experienceBannerImage = useExperienceBannerImage(props.universeId)

	local isUnavailable = gameInfo and gameInfo.isUnavailable == true
	local url = experienceBannerImage.status == "Success" and experienceBannerImage.url

	if isUnavailable or not url then
		return React.createElement(ExperienceDetailsBannerImageSkeleton)
	end

	return React.createElement(Image, {
		Image = experienceBannerImage.url,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
	})
end

return {
	Skeleton = React.memo(ExperienceDetailsBannerImageSkeleton),
	Error = React.memo(ExperienceDetailsBannerImageError),
}