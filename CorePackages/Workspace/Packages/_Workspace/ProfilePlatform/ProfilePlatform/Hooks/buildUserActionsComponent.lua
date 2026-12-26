local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local SocialCommon = require(parent.SocialCommon)
local Cryo = require(parent.Cryo)

local Component = require(ProfilePlatform.Types.Component)
local Enums = require(ProfilePlatform.Common.Enums)
local getSupportedActionsForProfileType = require(ProfilePlatform.Hooks.getSupportedActionsForProfileType)

local FFlagProfilePlatformEnableVR = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableVR)

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer
local FFlagProfilePlatformEnableTradeItems = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableTradeItems)

local function filterSupportedActions(data) -- 1 equivalent call inferred from this helper
	local supportedActions = getSupportedActionsForProfileType(Enums.ProfileTypes.User)

	return Cryo.List.filter(supportedActions, function(supportedAction): boolean
		if supportedAction == Enums.ProfileActions.QrCode then
			return if data and data.isProfileQrCodeEnabled then true else false
		end

		if supportedAction == Enums.ProfileActions.EditProfile then
			return if data and data.areWebViewsSupported then true else false
		end

		if FFlagProfilePlatformEnableCurrencyTransfer and supportedAction == Enums.ProfileActions.CurrencyTransfer then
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
end

local function buildUserActionsComponent(p, data)
	local offNetworkFriendRequest
	if p == SocialCommon.Enums.ContextualInfoTypes.OffNetworkFriendRequest then
		offNetworkFriendRequest = Enums.ContextualTypes.OffNetworkFriendRequest
	end

	local excludeContextualActions = if data and data.isSelfView then true else nil

	if FFlagProfilePlatformEnableVR then
		return {
			component = Enums.Components.Actions,
			context = offNetworkFriendRequest,
			supportedActions = filterSupportedActions(data), -- inferred equivalent call
			excludeContextualActions = excludeContextualActions,
			isActionsV2Supported = true,
		}
	end

	return {
		component = Enums.Components.Actions,
		context = offNetworkFriendRequest,
		supportedActions = getSupportedActionsForProfileType(Enums.ProfileTypes.User),
		excludeContextualActions = excludeContextualActions,
		isActionsV2Supported = true,
	}
end

return buildUserActionsComponent