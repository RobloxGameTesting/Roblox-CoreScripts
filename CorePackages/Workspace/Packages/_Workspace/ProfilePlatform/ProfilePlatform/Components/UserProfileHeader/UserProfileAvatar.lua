local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local UIBlox = require(parent.UIBlox)
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local React = require(parent.React)
local useStyle = UIBlox.Core.Style.useStyle
local useStyleMetadata = UIBlox.Core.Style.useStyleMetadata
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Image = Foundation.Image

local Constants = require(ProfilePlatform.Common.Constants)
local EditProfileBackground = require(parent.EditProfileBackground)
local DisplayBackground = EditProfileBackground.DisplayBackground

local EventNames = require(ProfilePlatform.Analytics.EventNames)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)

local Enums = require(ProfilePlatform.Common.Enums)
local useAvatarBackgroundFromWrapper = require(ProfilePlatform.Hooks.useAvatarBackgroundFromWrapper)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)

local FFlagProfilePlatformMeTabMobileProfileHero = require(parent.SharedFlags).FFlagProfilePlatformMeTabMobileProfileHero

local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader
local FFlagPPVBackgroundUse2DAsLoadingState = require(parent.SharedFlags).FFlagPPVBackgroundUse2DAsLoadingState
local FFlagPPVEnable3DBackground = require(parent.SharedFlags).FFlagPPVEnable3DBackground
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip

local FFlagProfilePlatformEnableAvatarBackground = require(parent.SharedFlags).FFlagProfilePlatformEnableAvatarBackground
local FFlagProfileAvatarSeamlessLoad = require(parent.SharedFlags).FFlagProfileAvatarSeamlessLoad
local FFlagProfileAvatarStandInBodyShape = require(parent.SharedFlags).FFlagProfileAvatarStandInBodyShape
local FFlagProfileAvatarLoadTelemetry = require(parent.SharedFlags).FFlagProfileAvatarLoadTelemetry

local function UserProfileAvatar(props)
	local style = useStyle()
	local styleMetadata = useStyleMetadata()

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.ProfileBackground)
	local profileAnalyticsContext = if FFlagProfileAvatarLoadTelemetry then useProfileAnalyticsContext() else nil

	local onAvatarLoadFinished = if FFlagProfileAvatarLoadTelemetry
		then React.useCallback(function(data)
			profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileAvatarLoaded, {
				statValue = data.loadTimeMs,
				status = data.succeeded and "Loaded" or "Failed",
				variant = not FFlagProfileAvatarSeamlessLoad and "Legacy"
					or FFlagProfileAvatarStandInBodyShape and "SeamlessBodyShape"
					or "Seamless",

				compositionTimedOut =
					if data.compositionTimedOut ~= nil then tostring(data.compositionTimedOut) else nil,
			})
		end, { profileAnalyticsContext })
		else nil

	local image
	if not FFlagPPVEnable3DBackground and FFlagProfilePlatformEnableAvatarBackground then
		image = useAvatarBackgroundFromWrapper()
	end

	local assetId
	if FFlagPPVEnable3DBackground then
		assetId = profileJsonComponent and profileJsonComponent.assetId or -1
	end

	local v = FFlagProfilePlatformEnableAvatarBackground and image ~= nil

	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.75),
		NumberSequenceKeypoint.new(0.55, 0.4),
		NumberSequenceKeypoint.new(0.8, 0.15),
		NumberSequenceKeypoint.new(1, 0),
	})

	local numberSequence2 = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0),
	})

	local height
	if FFlagProfilePlatformNewProfileHeader and props.height then
		height = props.height
	else
		height = Constants.USER_PROFILE_HEADER_HEIGHT
	end

	local v2
	if
		FFlagProfilePlatformMeTabMobileProfileHero
		and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
	then
		v2 = math.floor(
			height
				* Constants.ME_TAB_MOBILE_TOP_BACKGROUND_INSET_RATIO
				/ (Constants.ME_TAB_MOBILE_AVATAR_HEIGHT_ASPECT + Constants.ME_TAB_MOBILE_TOP_BACKGROUND_INSET_RATIO)
		)
	else
		v2 = 0
	end

	local v3
	if
		FFlagProfilePlatformMeTabMobileProfileHero
		and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
	then
		v3 = math.floor(height * Constants.ME_TAB_MOBILE_AVATAR_OFFSET_Y_RATIO)
	else
		v3 = 0
	end

	local height2
	if
		FFlagProfilePlatformMeTabMobileProfileHero
		and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
	then
		height2 = height - v2 + Constants.ME_TAB_MOBILE_AVATAR_EXTRA_HEIGHT
	else
		height2 = height - v2
	end

	local yOffset
	if
		FFlagProfilePlatformMeTabMobileProfileHero
		and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
	then
		yOffset = Constants.ME_TAB_MOBILE_AVATAR_DOWN_OFFSET - v3
	else
		yOffset = 0
	end

	local background

	if FFlagPPVEnable3DBackground then
		background = nil
	elseif FFlagProfilePlatformEnableAvatarBackground and image ~= nil then
		local ME_TAB_MOBILE_BACKGROUND_SCALE_X
		if
			FFlagProfilePlatformMeTabMobileProfileHero
			and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
		then
			ME_TAB_MOBILE_BACKGROUND_SCALE_X = Constants.ME_TAB_MOBILE_BACKGROUND_SCALE_X
		else
			ME_TAB_MOBILE_BACKGROUND_SCALE_X = 1.35
		end

		local ME_TAB_MOBILE_BACKGROUND_SCALE_Y
		if
			FFlagProfilePlatformMeTabMobileProfileHero
			and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
		then
			ME_TAB_MOBILE_BACKGROUND_SCALE_Y = Constants.ME_TAB_MOBILE_BACKGROUND_SCALE_Y
		else
			ME_TAB_MOBILE_BACKGROUND_SCALE_Y = 1.35
		end

		local vector2
		if
			FFlagProfilePlatformMeTabMobileProfileHero
			and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
		then
			vector2 = Vector2.new(0.5, 0)
		else
			vector2 = Vector2.new(0.5, 0.5)
		end

		local udim
		if
			FFlagProfilePlatformMeTabMobileProfileHero
			and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
		then
			udim = UDim2.fromScale(0.5, Constants.ME_TAB_MOBILE_BACKGROUND_OFFSET_Y_RATIO)
		else
			udim = UDim2.fromScale(0.5, 0.4)
		end
		background = React.createElement(Image, {
			Size = UDim2.fromScale(ME_TAB_MOBILE_BACKGROUND_SCALE_X, ME_TAB_MOBILE_BACKGROUND_SCALE_Y),
			AnchorPoint = vector2,
			Position = udim,
			Image = image,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1,
		})
	else
		background = React.createElement(ImageSetLabel, {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			Image = Images[style.Theme.PlayerBackgroundDefault.Image],
			ImageColor3 = if styleMetadata and styleMetadata.HasSurfaceOverrides
				then style.Theme.BackgroundUIDefault.Color:Lerp(
					style.Theme.PlayerBackgroundDefault.Color,
					style.Theme.Overlay.Transparency
				)
				else nil,
			ZIndex = 1,
		})
	end

	return React.createElement(
		if FFlagProfilePlatformNewProfileHeader then View else React.Fragment,
		{
			Size = if FFlagProfilePlatformNewProfileHeader then UDim2.new(1, 0, 0, height) else nil,
			ClipsDescendants = if FFlagProfilePlatformMeTabMobileProfileHero and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
				then true
				else nil,
		},
		{
			Background = background,
			AvatarThumbnail = if FFlagProfilePlatformMeTabMobileProfileHero and props.layoutVariant == Enums.ProfileAvatarLayoutVariant.MeTabMobile
				then React.createElement(View, {
					Size = UDim2.new(1, 0, 0, height2),
					Position = UDim2.new(0, 0, 1, yOffset),
					AnchorPoint = Vector2.new(0, 1),
					ZIndex = 2,
				}, {
					DisplayBackground = React.createElement(DisplayBackground, {
						height = height2,
						currentBackgroundId = assetId,
						userId = props.userId,
						userThumbnail = if FFlagPPVBackgroundUse2DAsLoadingState or FFlagProfileAvatarSeamlessLoad
							then props.userThumbnail
							else nil,

						cameraDistanceScale = Constants.ME_TAB_MOBILE_CAMERA_DISTANCE_SCALE,
						onAvatarLoadFinished = onAvatarLoadFinished,
						onSceneReady = if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip
							then props.onSceneReady
							else nil,
					}),
				})
				else React.createElement(DisplayBackground, {
					height = height,
					currentBackgroundId = assetId,
					userId = props.userId,
					userThumbnail = if FFlagPPVBackgroundUse2DAsLoadingState or FFlagProfileAvatarSeamlessLoad
						then props.userThumbnail
						else nil,

					onAvatarLoadFinished = onAvatarLoadFinished,
					onSceneReady = if FFlagProfileInspectAvatarSlideIn or FFlagProfileInspectAvatarShopChip
						then props.onSceneReady
						else nil,
				}),

			TopGradient = if FFlagPPVEnable3DBackground or FFlagProfilePlatformEnableAvatarBackground and v or FFlagProfilePlatformNewProfileHeader
				then nil
				else React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, Constants.USER_PROFILE_GRADIENT_HEIGHT),
					Position = UDim2.fromScale(0, 0),
					BackgroundColor3 = style.Theme.BackgroundDefault.Color,
					BorderSizePixel = 0,
					ZIndex = 3,
				}, {
					UIGradient = React.createElement("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}),
				}),
			BottomGradient = if FFlagProfilePlatformEnableAvatarBackground and v
				then nil
				else React.createElement("Frame", {
					Size = if FFlagProfilePlatformNewProfileHeader
						then UDim2.new(1, 0, 0, Constants.USER_PROFILE_GRADIENT_HEIGHT)
						else UDim2.new(1, 0, 0, height / 2),
					Position = UDim2.fromScale(0, 1),
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = style.Theme.BackgroundDefault.Color,
					BorderSizePixel = 0,
					ZIndex = 3,
				}, {
					UIGradient = React.createElement("UIGradient", {
						Rotation = 90,
						Transparency = if FFlagPPVEnable3DBackground then numberSequence else numberSequence2,
					}),
				}),
			CornerRadius = if FFlagProfilePlatformNewProfileHeader and props.isPeekView
				then React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) })
				else nil,
		}
	)
end

return UserProfileAvatar