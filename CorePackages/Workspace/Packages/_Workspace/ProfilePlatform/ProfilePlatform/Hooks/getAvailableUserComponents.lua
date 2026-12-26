local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local SocialCommon = require(parent.SocialCommon)
local Cryo = require(parent.Cryo)

local Component = require(ProfilePlatform.Types.Component)
local Enums = require(ProfilePlatform.Common.Enums)
local buildUserActionsComponent = require(ProfilePlatform.Hooks.buildUserActionsComponent)
local getSupportedActionsForProfileType = require(ProfilePlatform.Hooks.getSupportedActionsForProfileType)

local FFlagProfilePlatformEnableFavoriteExperiences = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableFavoriteExperiences)
local FFlagProfilePlatformEnableInventory = require(parent.SharedFlags).FFlagProfilePlatformEnableInventory
local FFlagProfilePlatformEnableStore = require(parent.SharedFlags).FFlagProfilePlatformEnableStore
local FFlagProfilePlatformEnableVR = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableVR)
local FFlagExperiencesOnProfile = require(parent.SharedFlags).FFlagExperiencesOnProfile
local FFlagProfilePlatformAddCurrentlyPlaying = require(ProfilePlatform.Flags.FFlagProfilePlatformAddCurrentlyPlaying)
local FFlagProfilePlatformEnableMoments = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableMoments)

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer
local FFlagProfilePlatformEnableTradeItems = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableTradeItems)
local FFlagEnableProfileCompletion = require(parent.SharedFlags).FFlagEnableProfileCompletion

local FFlagProfilePlatformRefreshActionsRespectPolicies = require(ProfilePlatform.Flags.FFlagProfilePlatformRefreshActionsRespectPolicies)
local FFlagProfilePlatformGracefulVisibility = require(ProfilePlatform.Flags.FFlagProfilePlatformGracefulVisibility)
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk
local FFlagLuaProfileWebParity = require(parent.SharedFlags).FFlagLuaProfileWebParity

local contexts = {
	[SocialCommon.Enums.ContextualInfoTypes.MutualFriends] = Enums.ContextualTypes.MutualFriends,
	[SocialCommon.Enums.ContextualInfoTypes.Frequents] = Enums.ContextualTypes.PlayedTogether,
}

return function(key, data)
	local v = FFlagLuaProfileWebParity and not (data and data.isInExperienceProfile)
	local list

	if FFlagProfilePlatformEnableVR then
		local userActionsComponent

		if FFlagProfilePlatformRefreshActionsRespectPolicies then
			userActionsComponent = buildUserActionsComponent(key, data)
		else
			local supportedActions = getSupportedActionsForProfileType(Enums.ProfileTypes.User)
			local filtered = Cryo.List.filter(supportedActions, function(supportedAction): boolean
				if supportedAction == Enums.ProfileActions.QrCode then
					return if data and data.isProfileQrCodeEnabled then true else false
				end

				if supportedAction == Enums.ProfileActions.EditProfile then
					return if data and data.areWebViewsSupported then true else false
				end

				if
					FFlagProfilePlatformEnableCurrencyTransfer
					and supportedAction == Enums.ProfileActions.CurrencyTransfer
				then
					return if data and data.canRenderTransferInProfile then true else false
				end

				if FFlagProfilePlatformEnableTradeItems and supportedAction == Enums.ProfileActions.TradeItems then
					return if data and data.areWebViewsSupported then true else false
				end

				if supportedAction == Enums.ProfileActions.Chat then
					return if data and data.canSeeChatTab ~= false then true else false
				end

				return true
			end)

			userActionsComponent = {
				component = Enums.Components.Actions,
				context = if key == SocialCommon.Enums.ContextualInfoTypes.OffNetworkFriendRequest
					then Enums.ContextualTypes.OffNetworkFriendRequest
					else nil,

				supportedActions = filtered,
				excludeContextualActions = if data and data.isSelfView then true else nil,
				isActionsV2Supported = true,
			}
		end

		list = {
			{
				component = Enums.Components.UserProfileHeader,
				context = contexts[key],
			},
			{ component = Enums.Components.SocialLinks },
			{ component = Enums.Components.About },
			{ component = Enums.Components.CurrentlyWearing },
			userActionsComponent,
		}
		table.insert(list, { component = Enums.Components.ProfileBackground })

		if v then
			table.insert(list, { component = Enums.Components.ViewMore })
		elseif data and data.areWebViewsSupported then
			table.insert(list, { component = Enums.Components.ViewFullProfile })
		end
	else
		local userActionsComponent
		if FFlagProfilePlatformRefreshActionsRespectPolicies then
			userActionsComponent = buildUserActionsComponent(key, data)
		else
			userActionsComponent = {
				component = Enums.Components.Actions,
				context = if key == SocialCommon.Enums.ContextualInfoTypes.OffNetworkFriendRequest
					then Enums.ContextualTypes.OffNetworkFriendRequest
					else nil,

				supportedActions = getSupportedActionsForProfileType(Enums.ProfileTypes.User),
				excludeContextualActions = if data and data.isSelfView then true else nil,
				isActionsV2Supported = true,
			}
		end

		list = {
			{
				component = Enums.Components.UserProfileHeader,

				context = if key == SocialCommon.Enums.ContextualInfoTypes.MutualFriends
					then Enums.ContextualTypes.MutualFriends
					else nil,
			},

			{ component = Enums.Components.SocialLinks },
			{ component = Enums.Components.About },
			{ component = Enums.Components.CurrentlyWearing },
			{
				component = if v then Enums.Components.ViewMore else Enums.Components.ViewFullProfile,
			},
			userActionsComponent,
		}
		table.insert(list, { component = Enums.Components.ProfileBackground })
	end

	if FFlagLuaProfileWebParity and v then
		table.insert(list, { component = Enums.Components.FavoriteExperiences })
		table.insert(list, { component = Enums.Components.PlayerBadges })
	elseif
		FFlagProfilePlatformEnableFavoriteExperiences
		and (not FFlagProfilePlatformEnableVR or data and data.areWebViewsSupported)
	then
		table.insert(list, { component = Enums.Components.FavoriteExperiences })
	end

	if
		FFlagProfilePlatformEnableInventory
		and (not FFlagProfilePlatformEnableVR or data and data.areWebViewsSupported)
	then
		table.insert(list, { component = Enums.Components.Inventory })
	end

	if FFlagProfilePlatformEnableStore and (not FFlagProfilePlatformEnableVR or data and data.areWebViewsSupported) then
		table.insert(list, { component = Enums.Components.Store })
	end

	if FFlagExperiencesOnProfile then
		table.insert(list, { component = Enums.Components.Experiences })
	end

	if FFlagEnableProfileCompletion then
		table.insert(list, { component = Enums.Components.ProfileCompletion })
	end

	if FFlagProfilePlatformAddCurrentlyPlaying then
		table.insert(list, { component = Enums.Components.CurrentlyPlaying })
	end

	if FFlagProfilePlatformGracefulVisibility then
		table.insert(list, { component = Enums.Components.Friends })
	end

	if FFlagProfilePlatformEnableMoments then
		table.insert(list, { component = Enums.Components.Moments })
	end

	if FFlagProfilePlatformSeededPymk then
		table.insert(list, { component = Enums.Components.SeededPymk })
	end

	return list
end