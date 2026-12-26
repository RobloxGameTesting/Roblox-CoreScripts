local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local SharedFlags = require(parent.SharedFlags)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local AppPage = RobloxAppEnums.AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local Enums = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums.ProfileTypes

local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local FFlagProfileAboutDetailsUseSheet = SharedFlags.FFlagProfileAboutDetailsUseSheet

return {
	[Enums.ProfileActions.ViewAbout] = if FFlagProfilePlatformNewProfileHeader
		then function(data)
			return {
				text = data.localized[Enums.ProfileActions.ViewAbout],
				onActivated = {
					[ProfileTypes.User] = function()
						data.analytics.fireAnalyticsEvent(EventNames.CTAButtonViewFullProfile, {
							buttonSurface = data.buttonSurface,
							btnContext = data.profileWrapperContext.sourceInfo.source,
						})

						local v = {
							name = AppPage.AboutDetailsSheet,
							extraProps = {
								sections = data.aboutSections,
								profileName = if FFlagProfileAboutDetailsUseSheet then data.aboutProfileName else nil,
							},
						}

						if FFlagSignalsNavP3Dispatch then
							navigationCommands.down(navigationCommands.fromLegacyPage(v))
						else
							data.dispatch(NavigateDown(v))
						end
					end,
				},
			}
		end
		else nil,
}