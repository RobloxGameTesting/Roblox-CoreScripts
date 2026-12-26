local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)

local FFlagExpChatNewInputBar = require(ExpChat.Flags.FFlagExpChatNewInputBar)
local FFlagExpChatFixInputBarOrphanBorder = require(ExpChat.Flags.FFlagExpChatFixInputBarOrphanBorder)
local selectSelectedTabName = require(ExpChat.selectSelectedTabName)
local FriendsChatTabName = require(parent.FriendsChat.FriendsChatTabName)

local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local GetFFlagTextChatEnableUniverseChatTabs = ExpChatShared.Flags.GetFFlagTextChatEnableUniverseChatTabs
local FFlagExpChatUseChatConfigStore = SharedFlags.FFlagExpChatUseChatConfigStore
local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore

local function getIsChatInputBarVisible(data, flag: boolean) -- 2 equivalent calls inferred from this helper
	local isChatInputBarEnabled = data.ChatVisibility.isChatInputBarEnabled
	if GetFFlagTextChatEnableUniverseChatTabs() and flag and isChatInputBarEnabled._propertyEnabled ~= nil then
		return isChatInputBarEnabled._topBarVisibility
			and isChatInputBarEnabled._coreGuiEnabled
			and not isChatInputBarEnabled._devTextBoxEnabled
	end
	return isChatInputBarEnabled.value
end

local function getSelectedTabType(data) -- 1 equivalent call inferred from this helper
	local channelTabs = data.ChannelTabs
	if channelTabs == nil or channelTabs.allChannelTabs == nil or channelTabs.selectedTabName == nil then
		return nil
	end
	local allChannelTab = channelTabs.allChannelTabs[channelTabs.selectedTabName]
	return allChannelTab and allChannelTab.Type or nil
end

return function(data, data2)
	local channelTabs = if FFlagExpChatUseChannelTabsStore then nil else data.ChannelTabs
	local selectedTabName
	if not FFlagExpChatUseChannelTabsStore and GetFFlagTextChatEnableUniverseChatTabs() then
		selectedTabName = selectSelectedTabName(data)
	end

	local v
	if FFlagExpChatUseChannelTabsStore then
		v = data2.isGlobalTabSelected == true
	else
		v = selectedTabName == "RBXGlobal"
	end

	local hasGlobalChannelTab = if FFlagExpChatUseChannelTabsStore then data2.hasGlobalChannelTab else false
	if not FFlagExpChatUseChannelTabsStore and GetFFlagTextChatEnableUniverseChatTabs() then
		hasGlobalChannelTab = channelTabs ~= nil
			and channelTabs.allChannelTabs ~= nil
			and channelTabs.allChannelTabs.RBXGlobal ~= nil
	end

	local channelTab = if FFlagExpChatUseChannelTabsStore then data2.hasFriendsChannelTab else false
	if not FFlagExpChatUseChannelTabsStore then
		channelTab = channelTabs ~= nil
			and channelTabs.allChannelTabs ~= nil
			and channelTabs.allChannelTabs[FriendsChatTabName] ~= nil
	end

	local selectedTabType = if FFlagExpChatUseChannelTabsStore then data2.selectedTabType else getSelectedTabType(data) -- inferred equivalent call

	local isFriendsChat = selectedTabType == "FriendsChat"
	local isExperienceChatRendered = not isFriendsChat

	return {
		isChatInputBarVisible = if FFlagExpChatFixInputBarOrphanBorder
			then getIsChatInputBarVisible(data, v) and isExperienceChatRendered -- inferred equivalent call
			else getIsChatInputBarVisible(data, v), -- inferred equivalent call

		isChatWindowVisible = data.ChatVisibility.isChatWindowEnabled.value,
		isChannelBarVisible = data.ChatVisibility.isChannelBarEnabled.value
			or GetFFlagTextChatEnableUniverseChatTabs()
				and hasGlobalChannelTab
				and data.ChatVisibility.isChatWindowEnabled.value
			or channelTab and data.ChatVisibility.isChatWindowEnabled.value,
		chatTopBarVisibility = data.ChatVisibility.isChatInputBarEnabled._topBarVisibility
			and data.ChatVisibility.isChatWindowEnabled._topBarVisibility,
		chatLayoutAlignment = data.ChatLayout.Alignment,
		chatWindowSettings = if FFlagExpChatUseChatConfigStore then nil else data.ChatLayout.ChatWindowSettings,
		clientSettings = data.ClientSettings,
		selectedTabType = if FFlagExpChatUseChannelTabsStore then nil else selectedTabType,
		renderingFriends = isFriendsChat,
		isExperienceChatRendered = isExperienceChatRendered,
		targetTextChannel = if FFlagExpChatPresetChatEnabled or FFlagExpChatNewInputBar
			then data.TextChannels and data.TextChannels.targetTextChannel
			else nil,
	}
end