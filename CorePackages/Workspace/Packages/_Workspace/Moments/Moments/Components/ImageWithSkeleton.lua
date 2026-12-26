local ContentProvider = game:GetService("ContentProvider")

local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local Foundation = require(parent.Foundation)

local FFlagMomentsImageWithSkeletonRetry = require(Moments.Flags.FFlagMomentsImageWithSkeletonRetry)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local View = Foundation.View

local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local options = {
	frequency = 3,
	dampingRatio = 1,
}

local function getCornerRadius(radius, tokens): UDim -- 1 equivalent call inferred from this helper
	if radius == Radius.Circle then
		return UDim.new(1, 0)
	end
	return UDim.new(0, tokens.Radius[radius])
end

local function ImageWithSkeleton(props)
	local tokens = useTokens()
	local radius = props.radius or Radius.Medium
	local image = props.Image
	local flag = image ~= nil and image ~= ""

	local state, setState = React.useState(flag)

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0, function()
		if image ~= nil and ContentProvider:GetAssetFetchStatus(image) == Enum.AssetFetchStatus.Success then
			setState(false)
		end
	end)

	local list = { image, flag }
	React.useEffect(function()
		setState(flag)

		if not flag or image == nil or image == "" then
			fn((ReactOtter.instant(0)))
			return
		end

		local isCurrent = true
		local function fadeInImage() -- 3 equivalent calls inferred from this helper
			if isCurrent then
				fn((ReactOtter.spring(1, options)))
			end
		end

		if ContentProvider:GetAssetFetchStatus(image) == Enum.AssetFetchStatus.Success then
			fadeInImage() -- inferred equivalent call
			return function()
				isCurrent = false
			end
		end

		fn((ReactOtter.instant(0)))

		if FFlagMomentsImageWithSkeletonRetry then
			local preloadImageWithRetry = require(script.Parent.preloadImageWithRetry)
			task.spawn(preloadImageWithRetry, image, {
				isCurrent = function()
					return isCurrent
				end,
				onSuccess = fadeInImage,
				onGiveUp = function()
					setState(false)
				end,
			})
			return function()
				isCurrent = false
			end
		end

		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ image }, function(a, b)
					if a == image and b == Enum.AssetFetchStatus.Success then
						fadeInImage() -- inferred equivalent call
					end
				end)
			end)

			if ContentProvider:GetAssetFetchStatus(image) == Enum.AssetFetchStatus.Success then
				fadeInImage() -- inferred equivalent call
			end
		end)

		return function()
			isCurrent = false
		end
	end, list)

	local imageStyle = props.imageStyle

	local imageStyle2 = if flag and imageStyle ~= nil
		then React.joinBindings({ imageStyle, animatedBinding }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			return {
				Color3 = item.Color3,
				Transparency = 1 - (1 - item.Transparency) * item2,
			}
		end)
		elseif flag then animatedBinding:map(function(value: number)
			return {
				Color3 = Color3.new(1, 1, 1),
				Transparency = 1 - value,
			}
		end)
		else imageStyle

	local groupTransparency = animatedBinding
	if imageStyle ~= nil then
		groupTransparency = React.joinBindings({ animatedBinding, imageStyle }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			return 1 - (1 - item) * (1 - (item2.Transparency or 0))
		end)
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
	}, {
		Image = React.createElement(Image, {
			tag = "size-full",
			Image = image,
			backgroundStyle = props.backgroundStyle,
			imageStyle = imageStyle2,
			cornerRadius = getCornerRadius(radius, tokens), -- inferred equivalent call
			ScaleType = props.ScaleType or Enum.ScaleType.Crop,
		}),

		SkeletonOverlay = if flag and state
			then React.createElement(View, {
				tag = "size-full",
				ZIndex = 2,
				GroupTransparency = groupTransparency,
			}, {
				Shimmer = React.createElement(Skeleton, {
					radius = radius,
					Size = UDim2.fromScale(1, 1),
				}),
			})
			else nil,
	})
end

return React.memo(ImageWithSkeleton)