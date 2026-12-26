local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local ExpChatShared = require(parent.ExpChatShared)
local SharedFlags = require(parent.SharedFlags)

local GetChannelTabsStore = require(ExpChat.Stores.GetChannelTabsStore)

local FFlagExpChatUseChannelTabsStore = SharedFlags.FFlagExpChatUseChannelTabsStore

local function requestSelectTab(key: string, flag: boolean?): boolean
	local store = ExpChatShared.context.store
	if store == nil then
		return false
	end

	if FFlagExpChatUseChannelTabsStore then
		local channelTabsStore = GetChannelTabsStore(false)
		if channelTabsStore.getChannelTabsState(false).allChannelTabs[key] == nil then
			return false
		end
		channelTabsStore.setTargetChannel(key, false, flag)
		return true
	end

	local channelTabs = store:getState().ChannelTabs
	if channelTabs == nil or channelTabs.allChannelTabs[key] == nil then
		return false
	end

	return true
end

return requestSelectTab