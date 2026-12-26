local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Promise = require(parent.Promise)
local SharedFlags = require(parent.SharedFlags)
local sources = require(parent.SocialLuaAnalytics).Analytics.Enums.Sources

local getProfileTrustedFriendActions = require(AppChat.Http.getProfileTrustedFriendActions)

local FFlagProfilePlatformAddTC = SharedFlags.FFlagProfilePlatformAddTC

local function createTrustedFriendAction(
	rawActionType: string,
	actionType: string,
	isDisabled: boolean,
	modalVariantOverride: string?
) -- 6 equivalent calls inferred from this helper
	return {
		rawActionType = rawActionType,
		actionType = actionType,
		isDisabled = isDisabled,
		modalVariantOverride = modalVariantOverride,
	}
end

local function normalizeTrustedFriendAction(items)
	for _, item in items do
		if item == "RemoveTrustedConnection" then
			return createTrustedFriendAction(item, "RemoveTrustedConnection", false) -- inferred equivalent call
		elseif item == "AddTrustedConnection" then
			if FFlagProfilePlatformAddTC then
				return createTrustedFriendAction(item, "AddTrustedConnection", false) -- inferred equivalent call
			end
		elseif item == "AddTrustedConnectionViaLink" then
			return createTrustedFriendAction(item, "AddTrustedConnection", false, sources.ShareLinkSender) -- inferred equivalent call
		elseif item == "PendingTrustedConnection" then
			if FFlagProfilePlatformAddTC then
				return createTrustedFriendAction(item, "AddTrustedConnection", true) -- inferred equivalent call
			end
		elseif item == "AddIncomingTrustedConnection" then
			if FFlagProfilePlatformAddTC then
				return createTrustedFriendAction(item, "AddIncomingTrustedConnection", false) -- inferred equivalent call
			end
		elseif item == "PendingIncomingTrustedConnection" then
			return createTrustedFriendAction(item, "AddIncomingTrustedConnection", true) -- inferred equivalent call
		end
	end

	return nil
end

local function getTrustedFriendAction(kind: string)
	if kind == "" then
		return Promise.resolve(nil)
	end

	return getProfileTrustedFriendActions(kind)
		:andThen(function(items)
			return normalizeTrustedFriendAction(items)
		end)
		:catch(function()
			return nil
		end)
end

return getTrustedFriendAction