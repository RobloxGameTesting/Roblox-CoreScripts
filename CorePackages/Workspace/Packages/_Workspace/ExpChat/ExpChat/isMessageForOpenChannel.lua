local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local FFlagExpChatUseChannelTabsStore = require(parent.SharedFlags).FFlagExpChatUseChannelTabsStore

local GetChannelTabsStore = if FFlagExpChatUseChannelTabsStore then require(ExpChat.Stores.GetChannelTabsStore) else nil

local function getOpenChannelName(p)
	local textChannels = p.TextChannels
	if textChannels == nil then
		return nil
	end

	local targetTextChannel = textChannels.targetTextChannel
	if targetTextChannel ~= nil and targetTextChannel.Name ~= nil then
		return targetTextChannel.Name
	end

	local selectedChannelName = textChannels.selectedChannelName

	local v
	if FFlagExpChatUseChannelTabsStore then
		v = GetChannelTabsStore(false).getChannelTabsState(false)
	else
		v = p.ChannelTabs
	end
	if selectedChannelName ~= nil and v ~= nil and v.allChannelTabs[selectedChannelName] ~= nil then
		return selectedChannelName
	end

	if v ~= nil then
		return v.selectedTabName or "RBXGeneral"
	end

	return selectedChannelName
end

local function getMessageChannelName(p, p2: string?) -- 1 equivalent call inferred from this helper
	local v

	if p2 ~= nil then
		v = p2
	elseif p.TextChannel ~= nil then
		v = p.TextChannel.Name
	else
		return nil
	end

	if v == "RBXSystem" then
		v = "RBXGeneral"
	end

	return v
end

local function isMessageForOpenChannel(p, p2, p3: string?): boolean
	local openChannelName = getOpenChannelName(p)
	local messageChannelName = getMessageChannelName(p2, p3) -- inferred equivalent call
	if openChannelName == nil or messageChannelName == nil then
		return true
	end

	return messageChannelName == openChannelName
end

return isMessageForOpenChannel