local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius
local IconButton = Foundation.IconButton
local List = Foundation.List
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local useLocalization = require(parent.Localization).Hooks.useLocalization
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local useProfileCardWidth = ProfilePlatformCommon.Hooks.useProfileCardWidth
local UserTile = require(parent.UserTile)

local EditProfileHeaderBar = require(EditProfile.BaseComponents.EditProfileHeaderBar)
local TextKeys = require(EditProfile.Common.TextKeys)
local FFlagEditProfileAlignBioTranslationKeys = require(EditProfile.Flags.FFlagEditProfileAlignBioTranslationKeys)
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab
local FFlagSplitPaneFullBleedEditProfile = require(parent.SharedFlags).FFlagSplitPaneFullBleedEditProfile
local FFlagFixNonTruncatedText = require(EditProfile.Flags.FFlagFixNonTruncatedText)
local FFlagEditProfileFramesEnabled = require(parent.SharedFlags).FFlagEditProfileFramesEnabled

local EditProfileProfileFramesSection = if FFlagEditProfileFramesEnabled
	then require(EditProfile.Components.EditProfileLanding.EditProfileProfileFramesSection)
	else nil

local defineFastString = tonumber(game:DefineFastString("EditProfileLandingTrailingWidthRatio", "0.4")) or 0.4

local v = {
	isContained = true,
	hasDivider = {
		hasDivider = true,
		isInset = false,
	},
}

local function renderRowTrailing(loading: boolean, text: string, yOffset: number, profileCardWidth: number?)
	if loading then
		return React.createElement(Skeleton, {
			Size = UDim2.new(0.3, 0, 0, yOffset),
			radius = Radius.Medium,
		})
	end

	if FFlagFixNonTruncatedText and profileCardWidth ~= nil then
		return React.createElement(Text, {
			tag = "auto-y text-body-small text-align-x-right text-truncate-end",
			Text = text,
			Size = UDim2.new(0, profileCardWidth * defineFastString, 0, 0),
		})
	end

	return React.createElement(Text, {
		tag = "auto-xy text-body-small text-truncate-end",
		Text = text,
	})
end

local function EditProfileLandingV2(props)
	local profileCardWidth = useProfileCardWidth()
	local tokens = useTokens()
	local fullBleed = (FFlagAXEnableProfileTab or FFlagSplitPaneFullBleedEditProfile) and props.fullBleed == true

	local displayName = if props.isPolicyEnabled then TextKeys.AgedUpDisplayName else TextKeys.DisplayName

	local localization = useLocalization({
		TopBarTitle = TextKeys.Title,
		UsernameLabel = TextKeys.Username,
		DisplayNameLabel = displayName,
		BioLabel = if FFlagEditProfileAlignBioTranslationKeys then TextKeys.Bio else TextKeys.About,
		BioPlaceholder = TextKeys.AboutPlaceholder,
	})

	local text
	if props.bioText ~= "" and props.bioText ~= nil then
		text = string.gsub(props.bioText, "\n", " ")
	else
		text = localization.BioPlaceholder
	end
	local size_400 = tokens.Size.Size_400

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
			{ tag = "col gap-xxlarge size-full-0 auto-y padding-xlarge" },
			{
				AvatarEditRow = React.createElement(
					View,
					{ tag = "size-full-2400", LayoutOrder = 1 },
					{
						AvatarContainer = React.createElement(
							View,
							{ tag = "position-center-center anchor-center-center size-2400-2400" },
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
										tag = "position-bottom-right anchor-bottom-right auto-xy radius-circle bg-over-media-0",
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
				TextComponentsList = React.createElement(List.Root, {
					testId = "TextComponentsList",
					LayoutOrder = 2,
					isContained = v.isContained,
					hasDivider = v.hasDivider,
				}, {
					EditDisplayNameRow = React.createElement(List.Item, {
						testId = "EditDisplayNameRow",
						title = localization.DisplayNameLabel,
						trailing = renderRowTrailing(
							props.areNamesLoading,
							props.displayName,
							size_400,
							if FFlagFixNonTruncatedText then profileCardWidth else nil
						),
						onActivated = if props.areNamesLoading
							then nil
							else { onActivated = props.settingButtonOnActivated.displayName },
						LayoutOrder = 1,
						ref = props.firstItemRef,
					}),
					UsernameEditRow = React.createElement(List.Item, {
						testId = "UsernameEditRow",
						title = localization.UsernameLabel,
						trailing = renderRowTrailing(
							props.areNamesLoading,
							props.username,
							size_400,
							if FFlagFixNonTruncatedText then profileCardWidth else nil
						),
						onActivated = if props.areNamesLoading
							then nil
							else { onActivated = props.settingButtonOnActivated.username },
						LayoutOrder = 2,
					}),
					BioEditRow = React.createElement(List.Item, {
						testId = "BioEditRow",
						title = localization.BioLabel,
						trailing = renderRowTrailing(
							props.isBioLoading,
							text,
							size_400,
							if FFlagFixNonTruncatedText then profileCardWidth else nil
						),
						onActivated =
							if props.isBioLoading then nil else {
								onActivated = props.settingButtonOnActivated.bio,
							},
						LayoutOrder = 3,
					}),
				}),
				ProfileFramesList = if EditProfileProfileFramesSection ~= nil
					then React.createElement(EditProfileProfileFramesSection, {
						userId = props.userId,
						onActivated = props.onProfileFramesActivated,
						layoutOrder = 3,
					})
					else nil,
			}
		),
	})
end

return EditProfileLandingV2