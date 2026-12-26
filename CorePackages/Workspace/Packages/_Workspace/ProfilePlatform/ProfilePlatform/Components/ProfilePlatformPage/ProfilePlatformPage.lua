local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local React = require(parent.React)
local useStyle = UIBlox.Core.Style.useStyle

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)
local getPeekViewOpenHeightByProfileType = require(ProfilePlatform.Utils.getPeekViewOpenHeightByProfileType)
local FFlagProfilePlatformEnableImpressions = require(parent.SharedFlags).FFlagProfilePlatformEnableImpressions

local function ProfilePlatformPage(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileType = profileWrapperContext.profileType

	local profileScrollContext = useProfileScrollContext()

	local profileFormFactor = useProfileFormFactor()
	local isWide = profileFormFactor.formFactor == Enums.ProfileFormFactor.Wide
	local isFullView = profileFormFactor.isFullView

	local style = useStyle()
	local theme = style.Theme

	local profileAnalyticsContext = if FFlagProfilePlatformEnableImpressions then useProfileAnalyticsContext() else nil

	local scrollViewPositionChangedSignal =
		if FFlagProfilePlatformEnableImpressions then profileAnalyticsContext.scrollViewPositionChangedSignal else nil

	local joined = Cryo.Dictionary.join({
		bottomPadding = React.createElement("Frame", {
			Size = UDim2.fromOffset(0, 8),
			BackgroundTransparency = 1,
			LayoutOrder = 99999,
		}),
	}, props.children)

	return React.createElement("Frame", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, getPeekViewOpenHeightByProfileType(profileType)),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,

		BackgroundTransparency = if profileType == Enums.ProfileTypes.Community and not isWide and not isFullView
			then theme.BackgroundContrast.Transparency
			else theme.BackgroundDefault.Transparency,
		BackgroundColor3 = if profileType == Enums.ProfileTypes.Community and not isWide and not isFullView
			then theme.BackgroundContrast.Color
			else theme.BackgroundDefault.Color,
		[React.Change.AbsolutePosition] = function(guiObject)
			profileScrollContext.setAbsoluteYPosition(guiObject.AbsolutePosition.Y)
			scrollViewPositionChangedSignal:fire()
		end,
	}, joined)
end

return ProfilePlatformPage