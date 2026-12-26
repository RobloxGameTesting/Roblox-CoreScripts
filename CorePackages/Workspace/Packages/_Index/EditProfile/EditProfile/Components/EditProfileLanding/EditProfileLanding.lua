local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local IconButton = Foundation.IconButton
local View = Foundation.View

local useLocalization = require(parent.Localization).Hooks.useLocalization
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local useProfileCardWidth = ProfilePlatformCommon.Hooks.useProfileCardWidth
local UserTile = require(parent.UserTile)

local EditComponentRow = require(EditProfile.BaseComponents.EditComponentRow)
local EditProfileHeaderBar = require(EditProfile.BaseComponents.EditProfileHeaderBar)
local TextKeys = require(EditProfile.Common.TextKeys)
local FFlagEditProfileAlignBioTranslationKeys = require(EditProfile.Flags.FFlagEditProfileAlignBioTranslationKeys)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagSplitPaneFullBleedEditProfile = require(parent.SharedFlags).FFlagSplitPaneFullBleedEditProfile

local function EditProfileLanding(props)
	local profileCardWidth = useProfileCardWidth()
	local fullBleed = (FFlagAXEnableProfileTab or FFlagSplitPaneFullBleedEditProfile) and props.fullBleed == true

	local displayName = if props.isPolicyEnabled then TextKeys.AgedUpDisplayName else TextKeys.DisplayName

	local localization = useLocalization({
		TopBarTitle = TextKeys.Title,
		UsernameLabel = TextKeys.Username,
		DisplayNameLabel = displayName,
		BioLabel = if FFlagEditProfileAlignBioTranslationKeys then TextKeys.Bio else TextKeys.About,
		BioPlaceholder = TextKeys.AboutPlaceholder,
	})

	return React.createElement(View, {
		tag = if FFlagAXEnableProfileTab or FFlagSplitPaneFullBleedEditProfile
			then {
				["col items-start bg-surface-0"] = true,
				["position-top-right anchor-top-right"] = not fullBleed,
				["size-full-full"] = fullBleed,
			}
			else "col items-start position-top-right anchor-top-right bg-surface-0",

		Size = if fullBleed then nil else UDim2.new(0, profileCardWidth, 1, 0),
	}, {
		TopBar = React.createElement(EditProfileHeaderBar, {
			onClose = props.onClose,
			headerText = localization.TopBarTitle,
		}),
		EditableComponents = React.createElement(
			View,
			{ tag = "col padding-xlarge gap-xxlarge size-full-0 auto-y" },
			{
				AvatarEditRow = React.createElement(
					View,
					{ tag = "size-full-2400", LayoutOrder = 1 },
					{
						AvatarContainer = React.createElement(
							View,
							{ tag = "size-2400-2400 position-center-center anchor-center-center" },
							{
								AvatarHeadshot = React.createElement(
									View,
									{ tag = "size-full-full" },
									{
										UserTile = React.createElement(UserTile.UserTile, {
											userId = props.userId,
											layoutMode = UserTile.LayoutMode.compact,
											onActivated = props.settingButtonOnActivated.avatar,
										}),
									}
								),
								EditAvatarIconButton = React.createElement(
									View,
									{
										tag = "position-bottom-right anchor-bottom-right auto-xy bg-over-media-0 radius-circle",
									},
									{
										IconButton = React.createElement(IconButton, {
											icon = IconName.PhotoCamera,
											size = IconSize.Small,
											onActivated = props.settingButtonOnActivated.avatar,
											isCircular = true,
											variant = ButtonVariant.Standard,
										}),
									}
								),
							}
						),
					}
				),
				TextComponentsList = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y bg-surface-100 radius-medium", LayoutOrder = 2 },
					{
						EditDisplayNameRow = React.createElement(EditComponentRow, {
							label = localization.DisplayNameLabel,
							currentValue = props.displayName,
							onActivated = if props.areNamesLoading
								then function() end
								else props.settingButtonOnActivated.displayName,
							layoutOrder = 1,
							shouldShimmer = props.areNamesLoading,
							forwardRef = props.firstItemRef,
						}),
						UsernameEditRow = React.createElement(EditComponentRow, {
							label = localization.UsernameLabel,
							currentValue = props.username,
							onActivated = props.settingButtonOnActivated.username,
							layoutOrder = 2,
							shouldShimmer = props.areNamesLoading,
						}),
						BioEditRow = React.createElement(EditComponentRow, {
							label = localization.BioLabel,
							currentValue = if props.bioText ~= "" and props.bioText ~= nil
								then props.bioText
								else localization.BioPlaceholder,
							onActivated = props.settingButtonOnActivated.bio,
							layoutOrder = 3,
							shouldShimmer = props.isBioLoading,
						}),
					}
				),
			}
		),
	})
end

return EditProfileLanding