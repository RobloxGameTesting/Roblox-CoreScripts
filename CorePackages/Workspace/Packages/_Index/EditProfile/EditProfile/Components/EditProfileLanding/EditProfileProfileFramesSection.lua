local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local BadgeShape = Foundation.Enums.BadgeShape
local BadgeVariant = Foundation.Enums.BadgeVariant
local Badge = Foundation.Badge
local List = Foundation.List
local View = Foundation.View

local useLocalization = require(parent.Localization).Hooks.useLocalization
local AvatarExperienceProfilePictureEditor = require(parent.AvatarExperienceProfilePictureEditor)
local ProfileFramePreviewThumbnail = AvatarExperienceProfilePictureEditor.ProfileFramePreviewThumbnail
local useUserAvatarConfigurations = AvatarExperienceProfilePictureEditor.useUserAvatarConfigurations

local useProfileFramesNewLabel = require(EditProfile.Hooks.useProfileFramesNewLabel)
local TextKeys = require(EditProfile.Common.TextKeys)
local FFlagProfileFramesNewLabelEnabled = require(EditProfile.Flags.FFlagProfileFramesNewLabelEnabled)

local v = {
	isContained = true,
	hasDivider = {
		hasDivider = true,
		isInset = false,
	},
}

local function EditProfileProfileFramesSection(props)
	local localization = useLocalization({
		ProfileFrameLabel = TextKeys.ProfileFrame,
		NewLabel = TextKeys.New,
	})

	local _, frameAssetId, v2 = useUserAvatarConfigurations(props.userId)
	local profileFramesNewLabel, fn = useProfileFramesNewLabel()

	local function onActivated()
		if FFlagProfileFramesNewLabelEnabled then
			fn()
		end
		props.onActivated()
	end

	return React.createElement(List.Root, {
		testId = "ProfileFramesList",
		LayoutOrder = props.layoutOrder,
		isContained = v.isContained,
		hasDivider = v.hasDivider,
	}, {
		ProfileFramesRow = React.createElement(List.Item, {
			testId = "ProfileFramesRow",
			title = localization.ProfileFrameLabel,
			trailing = React.createElement(
				View,
				{ tag = "row align-y-center gap-small auto-xy" },
				{
					NewLabel = if FFlagProfileFramesNewLabelEnabled and profileFramesNewLabel
						then React.createElement(Badge, {
							text = localization.NewLabel,
							variant = BadgeVariant.Contrast,
							shape = BadgeShape.Box,
						})
						else nil,

					ProfileFramePreview = if FFlagProfileFramesNewLabelEnabled and profileFramesNewLabel
						then nil
						else React.createElement(ProfileFramePreviewThumbnail, {
							frameAssetId = frameAssetId,
							isLoading = v2 == true,
						}),
				}
			),
			onActivated = if v2 then nil else { onActivated = onActivated },
			LayoutOrder = 1,
		}),
	})
end

return EditProfileProfileFramesSection