local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)

local CoverPhoto = require(ProfilePlatform.Components.CoverPhoto.CoverPhoto)

local function CoverPhotoContainer(props)
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.CoverPhoto) or {}
	local profileFormFactorInfo = useProfileFormFactor()
	local profileScrollContext = useProfileScrollContext()
	local parallaxOffset = profileScrollContext.scrollY / 2

	if profileJsonComponent.coverPhotoId == nil then
		return nil
	end

	local coverPhotoThumbnail = string.format(
		"rbxthumb://type=%s&id=%s&w=%d&h=%d",
		Constants.RbxthumbTypes.Asset,
		profileJsonComponent.coverPhotoId,
		1440,
		456
	)

	return React.createElement(CoverPhoto, {
		layoutOrder = props.layoutOrder,
		coverPhotoThumbnail = coverPhotoThumbnail,
		profileFormFactorInfo = profileFormFactorInfo,
		parallaxOffset = parallaxOffset,
		peekViewOpenPercent = profileScrollContext.peekViewOpenPercent,
	})
end

return CoverPhotoContainer