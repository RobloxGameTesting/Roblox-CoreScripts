local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local View = Foundation.View
local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local useTokens = Foundation.Hooks.useTokens

local Constants = require(TiltLoadingScreen.Constants)
local FFlagLoadingScreenMilestones = require(parent2.SharedFlags).FFlagLoadingScreenMilestones

local FFlagTiltLoadingScreenCompactLandscapeKeyart = require(parent.Flags.FFlagTiltLoadingScreenCompactLandscapeKeyart)
local TILT_DEGREES = Constants.KEYART.TILT_DEGREES

local Types = require(TiltLoadingScreen.Types)

local bindings = {
	rotation = React.createBinding(TILT_DEGREES),
	sizeScale = React.createBinding(1),
	coverTransparency = React.createBinding(1),
}
local bindings2 = {
	rotation = React.createBinding(-TILT_DEGREES),
	sizeScale = React.createBinding(1),
	groupTransparency = React.createBinding(0),
}

local function TiltKeyart(props)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local keyart = props.keyart or bindings
	local frame = props.frame or bindings2

	local size_
	if FFlagTiltLoadingScreenCompactLandscapeKeyart and props.compact then
		size_ = tokens.Size.Size_1800
	else
		size_ = tokens.Size.Size_2400
	end
	local scaled_size_ = size_ * 2
	local ratio = scaled_size_ / (math.cos(math.rad(TILT_DEGREES)) + math.sin(math.rad(TILT_DEGREES)))

	local onLoaded = React.useCallback(function(assetFetchStatus)
		if assetFetchStatus == Enum.AssetFetchStatus.Success then
			setState(true)
		end
	end, {})

	if FFlagLoadingScreenMilestones then
		React.useEffect(function()
			local onThumbnailLoaded = props.onThumbnailLoaded
			if not onThumbnailLoaded then
				return
			end
			if state and props.thumbnailUrl ~= "" then
				onThumbnailLoaded(props.thumbnailUrl)
			end
			return function()
				onThumbnailLoaded(nil)
			end
		end, { state, props.thumbnailUrl, props.onThumbnailLoaded })
	end

	return React.createElement(View, {
		Size = UDim2.fromOffset(scaled_size_, scaled_size_),
		testId = "tilt-keyart",
	}, {
		Square = React.createElement(View, {
			tag = "position-center-center anchor-center-center stroke-standard stroke-system-neutral",
			testId = "tilt-keyart-frame",
			Size = frame.sizeScale:map(function(value)
				return UDim2.fromOffset(ratio * value, ratio * value)
			end),
			Rotation = frame.rotation,
			GroupTransparency = frame.groupTransparency,
			Visible = frame.groupTransparency:map(function(value)
				return value < 1
			end),
			ZIndex = 1,
		}),
		Keyart = React.createElement(View, {
			tag = "position-center-center anchor-center-center",
			testId = "tilt-keyart-card",
			Size = keyart.sizeScale:map(function(value)
				return UDim2.fromOffset(ratio * value, ratio * value)
			end),
			Rotation = keyart.rotation,
			ZIndex = 2,
		}, {
			ThumbnailSkeleton = if not state
				then React.createElement(Skeleton, {
					tag = "size-full",
					ZIndex = 1,
					testId = "tilt-keyart-skeleton",
				})
				else nil,

			Thumbnail = if props.thumbnailUrl ~= ""
				then React.createElement(Image, {
					tag = "size-full radius-small",
					Image = props.thumbnailUrl,
					ScaleType = Enum.ScaleType.Crop,
					ImageTransparency = if state then 0 else 1,
					onLoaded = onLoaded,
					ZIndex = 2,
					testId = "tilt-keyart-thumbnail",
				})
				else nil,

			RevealCover = React.createElement(View, {
				tag = "size-full",
				backgroundStyle = keyart.coverTransparency:map(function(transparency)
					return {
						Color3 = tokens.Color.Extended.Black.Black_100.Color3,
						Transparency = transparency,
					}
				end),
				ZIndex = 3,
			}),
		}),
	})
end

return React.memo(TiltKeyart)