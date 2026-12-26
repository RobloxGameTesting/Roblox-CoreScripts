local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local SharedFlags = require(parent.SharedFlags)
local Enums = require(parent.CurrencyTransfers).Enums
local TransferDirection = Enums.TransferDirection
local TransferOrigination = Enums.TransferOrigination

local Enums2 = require(ProfilePlatform.Common.Enums)
local Types = require(ProfilePlatform.Components.CTARow.Types)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local ProfileTypes = Enums2.ProfileTypes

local FFlagProfilePlatformEnableCurrencyTransfer = SharedFlags.FFlagProfilePlatformEnableCurrencyTransfer

return {
	[Enums2.ProfileActions.CurrencyTransfer] = if FFlagProfilePlatformEnableCurrencyTransfer
		then function(data)
			return {
				text = data.localized[Enums2.ProfileActions.CurrencyTransfer],
				onActivated = {
					[ProfileTypes.User] = function()
						if data.buttonSurface == Enums2.ButtonSurface.ContextualMenu then
							data.analytics.fireAnalyticsEvent(EventNames.ContextualMenuButtonCurrencyTransfer, {
								buttonSurface = data.buttonSurface,
							})
						else
							data.analytics.fireAnalyticsEvent(EventNames.CTAButtonCurrencyTransfer, {
								buttonSurface = data.buttonSurface,
							})
						end
						local navigateToTransfer = data.navigateTo and data.navigateTo.navigateToTransfer
						if navigateToTransfer then
							navigateToTransfer({
								recipientUserId = data.profileId,
								direction = TransferDirection.Send,
								transferOrigination = TransferOrigination.Profile,
							})
						end
					end,
				},
			}
		end
		else nil,
}