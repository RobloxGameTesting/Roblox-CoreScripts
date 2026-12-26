local AppBlox = script:FindFirstAncestor("AppBlox")

local parent = AppBlox.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local useStyle = require(parent.UIBlox).Core.Style.useStyle

local MediaGalleryTypes = require(script.Parent.MediaGalleryTypes)

local v = {
	zIndex = 1,
	overlayTransparency = 0.5,
	animationConfig = {
		dampingRatio = 1,
		frequency = 20 / 3,
	},
}

local function CrossFadeAnimatedView(p)
	local joined = Cryo.Dictionary.join(v, p)
	local len = #joined.items
	local style = useStyle()

	local callback = React.useCallback(
		function()
			if joined.crossAnim.isCrossFade then
				joined.crossAnim.setCrossFade(false)
				joined.crossAnim.setCurrentIndex(joined.crossAnim.nextIndex)
			end
		end,
		{
			joined.crossAnim.isCrossFade,
			joined.crossAnim.nextIndex,
			joined.crossAnim.setCrossFade,
			joined.crossAnim.setCurrentIndex,
		}
	)

	local imageTransparency, fn = ReactOtter.useAnimatedBinding(0, callback)
	React.useEffect(
		function()
			if len < 2 then
				return
			end
			if joined.crossAnim.isCrossFade then
				fn(ReactOtter.spring(1, joined.animationConfig))
			else
				fn((ReactOtter.instant(0)))
			end
		end,
		{
			joined.crossAnim.isCrossFade,
			joined.crossAnim.nextIndex,
			joined.animationConfig,
		}
	)

	return React.createElement("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = joined.zIndex,
		Image = joined.items[joined.crossAnim.currentIndex].imageId,
		ScaleType = Enum.ScaleType.Crop,
		BackgroundTransparency = 1,
		ImageTransparency = imageTransparency,
	}, {
		NextImage = if len >= 2
			then React.createElement("ImageLabel", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(1, 1),
				Image = joined.items[joined.crossAnim.nextIndex].imageId,
				ScaleType = Enum.ScaleType.Crop,
				BackgroundTransparency = 1,
				ImageTransparency = imageTransparency:map(function(value)
					return 1 - value
				end),
			})
			else nil,

		Overlay = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = joined.overlayTransparency,
			BackgroundColor3 = style.Theme.Overlay.Color,
		}),
	})
end

return CrossFadeAnimatedView