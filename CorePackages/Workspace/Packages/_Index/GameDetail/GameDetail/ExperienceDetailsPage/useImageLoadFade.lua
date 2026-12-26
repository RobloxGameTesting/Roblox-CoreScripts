local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local options = {
	frequency = 3,
	dampingRatio = 1,
}

local function useImageLoadFade()
	local skeletonVisible, setSkeletonVisible = React.useState(true)

	local overlayTransparency, fn = ReactOtter.useAnimatedBinding(0, function()
		setSkeletonVisible(false)
	end)

	local onLoaded = React.useCallback(function(assetFetchStatus)
		if assetFetchStatus == Enum.AssetFetchStatus.Success then
			fn((ReactOtter.spring(1, options)))
		end
	end, {})

	return {
		onLoaded = onLoaded,
		skeletonVisible = skeletonVisible,
		overlayTransparency = overlayTransparency,
	}
end

return useImageLoadFade