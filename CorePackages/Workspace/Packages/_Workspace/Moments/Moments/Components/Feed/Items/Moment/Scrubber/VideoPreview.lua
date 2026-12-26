local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local useVideoScrubPreview = require(script.Parent.useVideoScrubPreview)

local Skeleton = Foundation.Skeleton
local View = Foundation.View
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local function VideoPreview(props)
	local tokens = useTokens()
	local preview = props.preview

	local groupTransparency = props.animationRatio:map(function(value: number)
		return 1 - value
	end)

	local transparency = groupTransparency:map(function(value: number)
		return getColorStyleWithTransparency(tokens.Color.Shift.Shift_400, value).Transparency or 0
	end)

	local state, setState = React.useState(preview.isLoading)
	local groupTransparency2, fn = ReactOtter.useAnimatedBinding(0, function()
		setState(false)
	end)

	React.useEffect(function()
		if not preview.isLoading then
			fn(ReactOtter.ease(1, {
				duration = 0.1,
				easingStyle = Enum.EasingStyle.Quad,
			}))
		end
	end, { preview.isLoading })

	local imageTransparency = groupTransparency2:map(function(value: number)
		return 1 - value
	end)

	return React.createElement(View, {
		tag = "size-2800 radius-medium bg-shift-200",
		aspectRatio = {
			AspectRatio = 0.5625,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width,
		},
		stroke = {
			Color = tokens.Color.Shift.Shift_400.Color3,
			Transparency = transparency,
			Thickness = tokens.Stroke.Thick,
		},
		GroupTransparency = groupTransparency,
		LayoutOrder = props.LayoutOrder,
	}, {
		FrameA = React.createElement("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = imageTransparency,
			ScaleType = Enum.ScaleType.Crop,
			ImageContent = preview.contentA,
			ZIndex = preview.frontIsA:map(function(flag: boolean)
				return if flag then 2 else 1
			end),
			ref = preview.imageARef,
		}),
		FrameB = React.createElement("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ImageTransparency = imageTransparency,
			ScaleType = Enum.ScaleType.Crop,
			ImageContent = preview.contentB,
			ZIndex = preview.frontIsA:map(function(flag: boolean)
				return if flag then 1 else 2
			end),
			ref = preview.imageBRef,
		}),

		SkeletonOverlay = if state
			then React.createElement(View, {
				tag = "size-full",
				ZIndex = 3,
				GroupTransparency = groupTransparency2,
			}, {
				Shimmer = React.createElement(Skeleton, {
					radius = Radius.Medium,
					Size = UDim2.fromScale(1, 1),
				}),
			})
			else nil,
	})
end

return React.memo(VideoPreview)