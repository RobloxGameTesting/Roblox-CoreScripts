local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)

local GetFriendsChatMetadataStore = require(AppChat.Stores.GetFriendsChatMetadataStore)
local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)
local result = require(AppChat.Logger):new(script.Name)

local function createFriendsChatSettingsStore()
	local friendsChatMetadataStore = GetFriendsChatMetadataStore(false)

	local signal, fn = Signals.createSignal(Enum.ChatRestrictionStatus.Unknown)

	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal(false)

	local function setThirdPartyChatRestrictionStatus(chatRestrictionStatus)
		fn(chatRestrictionStatus)
		if chatRestrictionStatus ~= Enum.ChatRestrictionStatus.Unknown then
			fn2(chatRestrictionStatus)
		elseif friendsChatMetadataStore.getCachedFriendsChatMetadata(false).data(false) == nil then
			fn2(nil)
		end
	end

	local function toggleDebugGroupChatEnabled()
		fn3(not signal3(false))
	end

	local function clearDebugGroupChatToggle()
		fn3(false)
	end

	local function reset()
		fn(Enum.ChatRestrictionStatus.Unknown)
		fn2(nil)
		fn3(false)
	end

	local computed = Signals.createComputed(function(p): boolean
		local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
		local chatRestrictionStatus = signal(p)
		if FFlagAppChatUseSignalsForChatSettings and chatRestrictionStatus == Enum.ChatRestrictionStatus.Unknown then
			chatRestrictionStatus = signal2(p) or chatRestrictionStatus
		end
		return data ~= nil
			and chatRestrictionStatus ~= Enum.ChatRestrictionStatus.Unknown
			and data.isChatEnabled == true
			and chatRestrictionStatus == Enum.ChatRestrictionStatus.NotRestricted
	end)

	local computed2 = Signals.createComputed(function(p): boolean
		local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
		local isEnabled = data ~= nil
			and data.isChatEnabled == true
			and data.isGroupChatEnabledByPrivacySetting == "enabled"
		return isEnabled ~= signal3(p)
	end)

	local computed3 = Signals.createComputed(function(p)
		local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
		return if data then data.isChatUserMessagesEnabled else nil
	end)

	local computed4 = Signals.createComputed(function(p)
		local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
		if data ~= nil and signal2(p) ~= nil then
			return retrievalStatus.Done
		end
		return retrievalStatus.NotStarted
	end)

	local computed5 = Signals.createComputed(function(p): boolean
		local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
		return data ~= nil and data.isChatEnabledByPrivacySetting == "enabled"
	end)

	local computed6 = Signals.createComputed(function(p): boolean
		local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
		return data ~= nil and data.isChatEnabledByGlobalRules == "enabled"
	end)

	local computed7 = Signals.createComputed(function(p)
		return signal(p) == Enum.ChatRestrictionStatus.NotRestricted
	end)

	local dispose = if SharedFlags.FFlagDebugFriendsChat
		then Signals.createEffect(function(p)
			local data = friendsChatMetadataStore.getCachedFriendsChatMetadata(p).data(p)
			result:debug(
				`Friends Chat eligibility: chatEnabled={tostring(computed(p))}`
					.. ` (accountChatEnabled={tostring(if data then data.isChatEnabled else nil)},`
					.. ` privacySetting={tostring(if data then data.isChatEnabledByPrivacySetting else nil)},`
					.. ` globalRules={tostring(if data then data.isChatEnabledByGlobalRules else nil)},`
					.. ` thirdPartyStatus={tostring(signal(p))});`
					.. ` chatUserMessagesEnabled={tostring(computed3(p))}`
			)
		end)
		else function() end

	return {
		getThirdPartyChatRestrictionStatus = signal,
		getChatEnabled = computed,
		getGroupChatEnabled = computed2,
		getChatUserMessagesEnabled = computed3,
		getRetrievalStatus = computed4,
		getPrivacySettingsEnabled = computed5,
		getGlobalRulesEnabled = computed6,
		getThirdPartyPrivacySettingsEnabled = computed7,
		setThirdPartyChatRestrictionStatus = setThirdPartyChatRestrictionStatus,
		toggleDebugGroupChatEnabled = toggleDebugGroupChatEnabled,
		clearDebugGroupChatToggle = clearDebugGroupChatToggle,
		reset = reset,
		dispose = dispose,
	}
end

return createFriendsChatSettingsStore