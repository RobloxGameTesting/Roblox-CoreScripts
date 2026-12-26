local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize

local View = Foundation.View

local UIBlox = require(parent.UIBlox)
local LoadableImage = UIBlox.App.Loading.LoadableImage

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileCardWidth = require(ProfilePlatform.Hooks.useProfileCardWidth)

local FFlagProfilePlatformCoverPhotoAspectRatio = require(ProfilePlatform.Flags.FFlagProfilePlatformCoverPhotoAspectRatio)

local function interpolateHeight(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function useMeasuredWidth(profileCardWidth: number)
	local state, setState = React.useState(profileCardWidth)
	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})
	return state, callback
end

local function CoverPhoto(props)
	local isWide = props.profileFormFactorInfo.formFactor == Enums.ProfileFormFactor.Wide
	local isPeekView = props.profileFormFactorInfo.formFactor == Enums.ProfileFormFactor.PeekView
	local isFullView = props.profileFormFactorInfo.isFullView

	local screenSize = useScreenSize()
	local v = 0
	local onAbsoluteSizeChanged
	if FFlagProfilePlatformCoverPhotoAspectRatio then
		local measuredWidth, callback = useMeasuredWidth(useProfileCardWidth(isWide))
		v = if isFullView then screenSize.X else measuredWidth
		onAbsoluteSizeChanged = callback
	end

	local yOffset = React.useMemo(
		function(): number
			if FFlagProfilePlatformCoverPhotoAspectRatio then
				local v2 = if isPeekView and not isFullView then 356 else 456
				return math.min(v / 3, v2)
			elseif isPeekView then
				return 393
			end
			return 456
		end,
		{
			isPeekView,
			isFullView,
			props.peekViewOpenPercent,
			if FFlagProfilePlatformCoverPhotoAspectRatio then v else nil,
		}
	)

	local result = React.useMemo(function()
		if FFlagProfilePlatformCoverPhotoAspectRatio then
			return yOffset
		elseif isPeekView and not isFullView then
			local peekViewOpenPercent = props.peekViewOpenPercent
			return peekViewOpenPercent * 98 + 295
		end

		return yOffset
	end, { isPeekView, isFullView, props.peekViewOpenPercent, yOffset })

	local yOffset2 = if FFlagProfilePlatformCoverPhotoAspectRatio then math.floor(result * 100 / 456) else 100

	local offset = result - yOffset2
	local yOffset3 = result - props.parallaxOffset
	local yOffset4 = offset - props.parallaxOffset

	local udim = if isFullView then UDim.new(0, screenSize.X) else UDim.new(1, 0)
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(udim, UDim.new(0, offset)),
		ZIndex = -1,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		ParallaxWrapper = React.createElement(View, {
			Size = UDim2.new(1, 0, 0, yOffset4),
			Position = UDim2.new(0, 0, 0, props.parallaxOffset),
		}, {
			CoverPhotoWrapper = React.createElement(View, {
				Size = UDim2.new(1, 0, 0, yOffset3),
				ClipsDescendants = true,
			}, {
				CoverPhoto = React.createElement(LoadableImage, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = props.coverPhotoThumbnail,
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.new(1, 0, 0, yOffset),
					useShimmerAnimationWhileLoading = true,
				}),
			}),
			GradientWrapper = React.createElement(View, {
				Size = UDim2.new(1, 0, 0, yOffset2),
				Position = UDim2.new(0, 0, 0, yOffset4),

				tag = (isWide or isFullView) and "bg-surface-0" or "bg-surface-100",
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 270,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.25, 0),
						NumberSequenceKeypoint.new(0.5, 0.1),
						NumberSequenceKeypoint.new(0.75, 0.5),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
		}),
	})
end

return CoverPhoto