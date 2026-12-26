local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local SharedFlags = require(parent.SharedFlags)
local FStringAppChatFriendsTabIxpLayer = require(AppChat.Flags.FStringAppChatFriendsTabIxpLayer)

local FFlagFriendsChatUseViewRecyclerConversationList = require(AppChat.Flags.FFlagFriendsChatUseViewRecyclerConversationList)
local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)
local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)
local FFlagExpChatFriendsTabRequireDefaultChannels = SharedFlags.FFlagExpChatFriendsTabRequireDefaultChannels
local FFlagFriendsChatHasFriendsGate = SharedFlags.FFlagFriendsChatHasFriendsGate

local Players = game:GetService("Players")

local v = SharedFlags.FFlagFriendsChatSuggestedUsers and FFlagFriendsChatUseViewRecyclerConversationList

local GetAppPolicyStore = require(parent.UniversalAppPolicy).GetAppPolicyStore

local friendsStore
if FFlagFriendsChatHasFriendsGate then
	friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()
end

local exposureHandler = IXPNavigationUtils.createExposureHandler(FStringAppChatFriendsTabIxpLayer)

local function FriendsChatExperimentExposureEventReceiver()
	local friendsChatSettingsStore = GetFriendsChatSettingsStore(false)

	local createDefaultTextChannels = React.useMemo(function()
		return game:GetService("TextChatService").CreateDefaultTextChannels
	end, {})
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local canSeeFriendsTab = GetAppPolicyStore(false).getAppPolicy(p).getCanSeeFriendsTab()

			local v2 = true
			if FFlagFriendsChatHasFriendsGate then
				v2 = false
				local localPlayer = Players.LocalPlayer
				if localPlayer then
					local friendsCount = friendsStore.GetFriendsCountByUserId(tostring(localPlayer.UserId))
					local data = if friendsCount then friendsCount.data(p) else nil
					v2 = data ~= nil and (v or data > 0)
				end
			end

			return canSeeFriendsTab
				and v2
				and friendsChatSettingsStore.getChatEnabled(p)
				and friendsChatSettingsStore.getChatUserMessagesEnabled(p) ~= false
				and (not FFlagExpChatFriendsTabRequireDefaultChannels or createDefaultTextChannels)
		end)
	end, { friendsChatSettingsStore, createDefaultTextChannels })
	local signalState = SignalsReact.useSignalState(computed)

	React.useEffect(function()
		if signalState then
			exposureHandler()
		end
	end, { signalState })

	return nil
end

return FriendsChatExperimentExposureEventReceiver