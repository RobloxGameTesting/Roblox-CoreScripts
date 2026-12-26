local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Foundation = require(parent.Foundation)

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes

local FFlagProfilePlatformEnableEditAppearanceMenu = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditAppearanceMenu)

local FFlagProfilePlatformEditBackgroundMenuItem = require(ProfilePlatform.Flags.FFlagProfilePlatformEditBackgroundMenuItem)
local FFlagProfilePlatformEnableEditLook = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditLook)

return {
	[Enums.ProfileActions.EditAppearance] = if FFlagProfilePlatformEnableEditAppearanceMenu
		then function(data)
			return {
				text = data.localized[Enums.ProfileActions.EditAppearance],
				variant = ButtonVariant.Emphasis,
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.CTAButtonEditAppearance, {
							buttonSurface = data.buttonSurface,
						})
					end,
				},
			}
		end
		else nil,

	[Enums.ProfileActions.EditAvatar] = function(data)
		return {
			text = data.localized[Enums.ProfileActions.EditAvatar],
			icon = if FFlagProfilePlatformEnableEditAppearanceMenu then IconName.Person else nil,
			onActivated = {
				[ProfileTypes.User] = function()
					data.analytics.fireAnalyticsEvent(
						if FFlagProfilePlatformEnableEditAppearanceMenu then EventNames.EditAppearanceMenuEditAvatar else EventNames.CTAButtonEditAvatar,
						{ buttonSurface = data.buttonSurface }
					)
					data.navigateTo.editAvatar()
				end,
			},
		}
	end,

	[Enums.ProfileActions.EditLook] = if FFlagProfilePlatformEnableEditLook
		then function(data)
			return {
				text = data.localized[Enums.ProfileActions.EditLook],
				icon = IconName.Person,
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.CTAButtonEditLook, {
							buttonSurface = data.buttonSurface,
						})
						data.navigateTo.editAvatar()
					end,
				},
			}
		end
		else nil,

	[Enums.ProfileActions.EditEmotes] = if FFlagProfilePlatformEnableEditAppearanceMenu
		then function(data)
			return {
				text = data.localized[Enums.ProfileActions.EditEmotes],
				icon = IconName.SquareFaceWavingHand,
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.EditAppearanceMenuEditEmote, {
							buttonSurface = data.buttonSurface,
						})
						local editEmotes = data.navigateTo.editEmotes
						if editEmotes then
							editEmotes()
						end
					end,
				},
			}
		end
		else nil,

	[Enums.ProfileActions.SwitchAvatar] = if FFlagProfilePlatformEnableEditAppearanceMenu
		then function(data)
			return {
				text = data.localized[Enums.ProfileActions.SwitchAvatar],
				icon = IconName.PersonStandingArrowReverse,
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.EditAppearanceMenuSwitchAvatar, {
							buttonSurface = data.buttonSurface,
						})
						local switchAvatar = data.navigateTo.switchAvatar
						if switchAvatar then
							switchAvatar()
						end
					end,
				},
			}
		end
		else nil,

	[Enums.ProfileActions.EditBackground] = if FFlagProfilePlatformEnableEditAppearanceMenu and FFlagProfilePlatformEditBackgroundMenuItem
		then function(data)
			return {
				text = data.localized[Enums.ProfileActions.EditBackground],
				icon = IconName.Image,
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.EditAppearanceMenuEditBackground, {
							buttonSurface = data.buttonSurface,
						})
						local editBackground = data.navigateTo.editBackground
						if editBackground then
							editBackground()
						end
					end,
				},
			}
		end
		else nil,
}