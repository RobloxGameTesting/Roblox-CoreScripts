local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)

local ThirdPartyChatSettingsLoaded = require(AppChat.Actions.ThirdPartyChatSettingsLoaded)
local GetFriendsChatMetadataStore = require(AppChat.Stores.GetFriendsChatMetadataStore)
local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)

local function handleGetMetadataSucceeded(p)
	GetFriendsChatMetadataStore(false).updateFriendsChatMetadata(p.responseBody)
end

local function handleThirdPartyChatSettingsLoaded(p)
	GetFriendsChatSettingsStore(false).setThirdPartyChatRestrictionStatus(p.status)
end

local dict = {
	[AppChatNetworking.rodux.GetMetadata.Succeeded.name] = handleGetMetadataSucceeded,
	[ThirdPartyChatSettingsLoaded.name] = handleThirdPartyChatSettingsLoaded,
}

local function SignalsFriendsChatSettingsMiddleware(callback, _)
	return function(p)
		local result = callback(p)

		if FFlagAppChatUseSignalsForChatSettings then
			return result
		end

		local fn = dict[p.type]
		if fn then
			fn(p)
		end

		return result
	end
end

return SignalsFriendsChatSettingsMiddleware