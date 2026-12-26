local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle
local useLastInputMode = FocusNavigationUtils.useLastInputMode
local Constants = require(ProfilePlatform.Common.Constants)
local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader
local FFlagProfileInspectAvatarSlideIn = require(parent.SharedFlags).FFlagProfileInspectAvatarSlideIn
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)

local useInspectAvatarChromeFade = if FFlagProfileInspectAvatarSlideIn
	then require(ProfilePlatform.Components.InspectAvatar.SlideIn.useInspectAvatarChromeFade)
	else nil

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Divider = Foundation.Divider

local iconsnavigationclose = Images["icons/navigation/close"]

local sum = Constants.USER_PROFILE_HEADER_HEIGHT + Constants.CTA_BUTTON_HEIGHT + Constants.PAGE_PADDING

local function ProfileTopBar(props)
	local isFocus = useLastInputMode() == "Focus"
	local style = useStyle()

	local groupTransparency
	if FFlagProfileInspectAvatarSlideIn then
		local profileId = useProfileWrapperContext().profileId
		groupTransparency = useInspectAvatarChromeFade(tostring(profileId))
	end

	local profileScrollContext = useProfileScrollContext()
	local scrollY = if profileScrollContext then profileScrollContext.scrollY else 0

	local onActivated = React.useCallback(function()
		props.navigateBack()
	end, { props.navigateBack })

	local yOffset = if FFlagProfilePlatformNewProfileHeader then nil else 10

	local transparency = React.useMemo(function()
		if props.backgroundTransparency ~= nil then
			return props.backgroundTransparency
		end

		local v = sum - 50
		if v > scrollY then
			return 1
		elseif scrollY >= sum then
			return 0
		end

		local v2 = (scrollY - v) / 50
		return 1 - v2
	end, { props.backgroundTransparency, scrollY })
	local topBar = React.createElement(View, {
		tag = "bg-surface-0 position-top-left size-full-full",
		backgroundStyle = { Transparency = transparency },
		ZIndex = 100,
	}, {
		LeftNavigationButton = if not isFocus and not props.hideNavigationButton
			then React.createElement(View, {
				tag = "bg-over-media-0 radius-circle",
				AnchorPoint = if FFlagProfilePlatformNewProfileHeader then Vector2.new(0, 0.5) else nil,
				Position = if FFlagProfilePlatformNewProfileHeader
					then UDim2.new(0, 10, 0.5, 0)
					else UDim2.new(0, 10, 0, yOffset),
				Size = UDim2.new(0, 36, 0, 36),
				onActivated = onActivated,
				backgroundStyle = {
					Transparency = 1 - transparency,
				},
			}, {
				InnerButton = React.createElement("ImageButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					[React.Event.Activated] = onActivated,
				}, {
					CloseButtonImage = React.createElement(ImageSetLabel, {
						Size = UDim2.new(0, 24, 0, 24),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = iconsnavigationclose,
						ImageColor3 = style.Theme.IconEmphasis.Color,
						ImageTransparency = style.Theme.IconEmphasis.Transparency,
						BackgroundTransparency = 1,
					}),
				}),
			})
			else nil,

		BottomDivider = React.createElement(Divider, {
			Position = UDim2.new(0, 0, 1, -1),
			Size = UDim2.new(1, 0, 0, 1),
			Visible = transparency < 1,
		}),
	})

	if FFlagProfileInspectAvatarSlideIn and groupTransparency then
		return React.createElement(View, {
			tag = "size-full",
			GroupTransparency = groupTransparency,
			ZIndex = 100,
		}, { TopBar = topBar })
	end
	return topBar
end

return ProfileTopBar