local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local VerifiedBadges = require(parent.VerifiedBadges)

local Enums = require(ProfilePlatform.Common.Enums)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)

local FFlagEnablePressingCommunityOwnerInPeekView = require(ProfilePlatform.Flags.FFlagEnablePressingCommunityOwnerInPeekView)

local CommunityProfileHeader = require(ProfilePlatform.Components.CommunityProfileHeader.CommunityProfileHeader)

local function CommunityProfileHeaderContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId

	local profileJsonComponent = useProfileJsonComponent(Enums.Components.CommunityProfileHeader)
	local name
	if profileJsonComponent.isVerified then
		name = `{profileJsonComponent.name}{VerifiedBadges.emoji.verified}`
	else
		name = profileJsonComponent.name
	end
	local ownerName
	if profileJsonComponent.ownerIsVerified then
		ownerName = `{profileJsonComponent.ownerName}{VerifiedBadges.emoji.verified}`
	else
		ownerName = profileJsonComponent.ownerName
	end
	local deepValue = getDeepValue(profileJsonComponent, "counts.membersCount") or 0

	local rbxthumb = getRbxthumbWithTypeSizeAndOptions(profileId, Constants.RbxthumbTypes.GroupIcon, 150)
	local ownerUserId = if FFlagEnablePressingCommunityOwnerInPeekView then profileJsonComponent.ownerUserId else nil

	return React.createElement(CommunityProfileHeader, {
		layoutOrder = props.layoutOrder,
		name = name,
		ownerName = ownerName,
		membersCount = deepValue,
		hasSocialModules = profileJsonComponent.hasSocialModules,
		thumbnail = rbxthumb,
		ownerUserId = if FFlagEnablePressingCommunityOwnerInPeekView then ownerUserId else nil,
	})
end

return CommunityProfileHeaderContainer