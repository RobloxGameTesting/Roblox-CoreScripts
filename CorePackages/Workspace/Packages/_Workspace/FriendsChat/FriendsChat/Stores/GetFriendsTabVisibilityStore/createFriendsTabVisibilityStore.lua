local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)

local GetFriendsChatSettingsStore = require(parent.AppChat.GetFriendsChatSettingsStore)
local getLocalUserId = require(script.Parent.Parent.Parent.Utils.getLocalUserId)
local FFlagExpChatFriendsRespectWindowEnabled = require(FriendsChat.Flags.FFlagExpChatFriendsRespectWindowEnabled)
local FFlagFriendsChatSuggestedUsers = require(FriendsChat.Flags.FFlagFriendsChatSuggestedUsers)

local FIntFriendsChatSuggestedUsersFriendCountThreshold = require(FriendsChat.Flags.FIntFriendsChatSuggestedUsersFriendCountThreshold)

local FFlagExpChatCanShowFriendsTab = SharedFlags.FFlagExpChatCanShowFriendsTab
local FFlagExpChatFriendsTabRequireDefaultChannels = SharedFlags.FFlagExpChatFriendsTabRequireDefaultChannels
local FFlagFriendsChatHasFriendsGate = SharedFlags.FFlagFriendsChatHasFriendsGate
local FFlagExpChatFriendsTabFewFriendsUserExposure = SharedFlags.FFlagExpChatFriendsTabFewFriendsUserExposure

local TextChatService = game:GetService("TextChatService")

local GetAppPolicyStore = require(parent.UniversalAppPolicy).GetAppPolicyStore

local friendsStore
if FFlagFriendsChatHasFriendsGate then
	friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()
end

local function getLocalUserFriendsCount(p, userId) -- 1 equivalent call inferred from this helper
	if p == nil then
		return nil
	end
	local localUserId = getLocalUserId()
	if localUserId == nil then
		return nil
	end
	local friendsCount = p.GetFriendsCountByUserId(tostring(localUserId))
	return if friendsCount then friendsCount.data(userId) else nil
end

local function createFriendsTabVisibilityStore()
	local friendsChatSettingsStore = GetFriendsChatSettingsStore(false)

	local createDefaultTextChannels = TextChatService.CreateDefaultTextChannels
	local fn
	local enabledChangedConnection
	if FFlagExpChatFriendsRespectWindowEnabled then
		local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		local signal, fn2 = Signals.createSignal(chatWindowConfiguration == nil or chatWindowConfiguration.Enabled)
		fn = signal
		if chatWindowConfiguration then
			enabledChangedConnection = chatWindowConfiguration:GetPropertyChangedSignal("Enabled"):Connect(function()
				fn2(chatWindowConfiguration.Enabled)
			end)
		end
	end

	local computed = Signals.createComputed(function(p)
		if FFlagExpChatFriendsRespectWindowEnabled and not fn(p) then
			return false
		end

		local canSeeFriendsTab = GetAppPolicyStore(false).getAppPolicy(p).getCanSeeFriendsTab()

		local v = true
		if FFlagFriendsChatHasFriendsGate and FFlagExpChatCanShowFriendsTab then
			v = false
			local localUserId = getLocalUserId()
			if localUserId ~= nil then
				local friendsCount = friendsStore.GetFriendsCountByUserId(tostring(localUserId))
				local data = if friendsCount then friendsCount.data(p) else nil
				v = data ~= nil and (FFlagFriendsChatSuggestedUsers or data > 0)
			end
		end

		return FFlagExpChatCanShowFriendsTab
			and canSeeFriendsTab
			and v
			and friendsChatSettingsStore.getChatEnabled(p)
			and friendsChatSettingsStore.getChatUserMessagesEnabled(p) ~= false
			and (not FFlagExpChatFriendsTabRequireDefaultChannels or createDefaultTextChannels)
	end)

	local function isFriendsTabEligible(p, p2, callback)
		if FFlagExpChatFriendsRespectWindowEnabled and not fn(p) then
			return false
		end

		local canSeeFriendsTab = GetAppPolicyStore(false).getAppPolicy(p).getCanSeeFriendsTab()

		local v = callback == nil or callback(getLocalUserFriendsCount(p2, p)) -- inferred equivalent call

		return FFlagExpChatCanShowFriendsTab
			and canSeeFriendsTab
			and v
			and friendsChatSettingsStore.getChatEnabled(p)
			and friendsChatSettingsStore.getChatUserMessagesEnabled(p) ~= false
			and (not FFlagExpChatFriendsTabRequireDefaultChannels or createDefaultTextChannels)
	end

	if FFlagExpChatFriendsTabFewFriendsUserExposure then
		computed = Signals.createComputed(function(p)
			return isFriendsTabEligible(
				p,
				friendsStore,
				if FFlagFriendsChatHasFriendsGate and FFlagExpChatCanShowFriendsTab then function(p: number?)
					return p ~= nil and (FFlagFriendsChatSuggestedUsers or p > 0)
				end else nil
			)
		end)
	end

	local computed2 = Signals.createComputed(function(p)
		return isFriendsTabEligible(p, friendsStore or DataHydration.Friends.FriendsStore.get(), function(p: number?)
			return p ~= nil and p < FIntFriendsChatSuggestedUsersFriendCountThreshold
		end)
	end)

	return {
		getIsFriendsTabVisible = computed,
		getIsEligibleForFewFriendsUserExposure = computed2,
		dispose = function()
			if enabledChangedConnection then
				enabledChangedConnection:Disconnect()
				enabledChangedConnection = nil
			end
		end,
	}
end

return createFriendsTabVisibilityStore