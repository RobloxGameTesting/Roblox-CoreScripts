local ExpChat = script:FindFirstAncestor("ExpChat")

local FriendsChatChannelAdded = require(ExpChat.Actions.FriendsChatChannelAdded)
local LocalTextChannelParticipantAdded = require(ExpChat.Actions.LocalTextChannelParticipantAdded)
local UniverseChatChannelAdded = require(ExpChat.Actions.UniverseChatChannelAdded)
local StickyTabObserver = require(script.Parent.StickyTabObserver)
local StickyTabsStore = require(script.Parent.StickyTabsStore)

local functions = {
	[LocalTextChannelParticipantAdded.name] = function(p)
		return p.textChannel.Name
	end,
	[UniverseChatChannelAdded.name] = function(p)
		return p.channelName
	end,
	[FriendsChatChannelAdded.name] = function(p)
		return p.channelName
	end,
}

local function stickyTabMiddleware(callback, object)
	return function(p)
		local result = callback(p)

		local kind = if type(p) == "table" then p.type else nil
		local fn = if type(kind) == "string" then functions[kind] else nil
		if fn then
			local result2 = fn(p)

			local channelTabs = object:getState().ChannelTabs
			if channelTabs and channelTabs.allChannelTabs[result2] then
				StickyTabObserver:goToStickyTab(result2)
			end
		end

		return result
	end
end

return stickyTabMiddleware