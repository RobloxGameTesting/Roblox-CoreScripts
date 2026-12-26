local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local byEmptyState = {
	friends = {
		icon = "rbxasset://textures/ui/LuaChat/icons/ic-friends.png",
		copy = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.MakeFriendsToParty"
			or "Feature.Chat.Message.MakeConnectionsToChat",
		cta = "Feature.SettingsHub.Label.NoFriendsScreen",
	},

	regional = {
		icon = "icons/status/oof_xlarge",
		copy = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.PartyUnavailableRegion"
			or "Feature.Chat.Message.ChatUnavailableRegion",
		cta = nil,
	},

	privacy = {
		icon = "rbxasset://textures/ui/LuaChat/icons/ic-friends.png",
		copy = GetFFlagIsSquadEnabled() and "Feature.Chat.Message.EnableParty.FriendsRename"
			or "Feature.Chat.Message.EnableChat.FriendsRename",
		cta = "Feature.Chat.Label.PrivacySettings",
	},

	thirdParty = {
		icon = "rbxasset://textures/ui/LuaChat/icons/ic-friends.png",
		copy = "Feature.Chat.Message.ChatIsDisabledByPrivacySetting",
		cta = nil,
	},
	fallback = {
		icon = "icons/status/oof_xlarge",
		copy = "CommonUI.Messages.Response.PageError",
		cta = nil,
	},
}

local function getEmptyStateFromProps(props): string -- 1 equivalent call inferred from this helper
	if props.chatEnabled then
		return "friends"
	elseif not props.globalRulesEnabled then
		return "regional"
	elseif not props.privacySettingsEnabled then
		return "privacy"
	end
	if not props.thirdPartyPrivacySettingsEnabled then
		return "thirdParty"
	end

	return "fallback"
end

local function NoConversationsLanding(props)
	local emptyState = getEmptyStateFromProps(props) -- inferred equivalent call
	local entry = byEmptyState[emptyState]
	local hasCta = entry.cta ~= nil
	if
		emptyState == "friends" and not props.canNavigateToAddFriends
		or emptyState == "privacy" and not props.canNavigateToPrivacySettings
	then
		hasCta = false
	end

	local localization = useLocalization({
		callToAction = entry.cta or "Feature.Chat.Label.PrivacySettings",
		copy = entry.copy,
	})

	React.useEffect(function()
		if props.fireRenderEvent then
			props.fireRenderEvent(emptyState)
		end
	end, { props.fireRenderEvent, emptyState })

	return React.createElement(Foundation.Empty, {
		icon = {
			name = entry.icon,
			size = "XLarge",
		},
		text = localization.copy,
		button = if hasCta
			then {
				text = localization.callToAction,
				icon = "icons/navigation/externallink_medium",
				onActivated = function()
					props.onCallToAction(emptyState)
				end,
			}
			else nil,
	})
end

return NoConversationsLanding