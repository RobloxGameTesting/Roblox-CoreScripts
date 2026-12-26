local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)

local RoactChatAnalytics = {}
RoactChatAnalytics.__index = RoactChatAnalytics

RoactChatAnalytics.DiagCounters = {
	FetchedOlderConversation = game:DefineFastString(
		"RoactChatFetchedOlderConversationCounter",
		"RoactChatFetchedOlderConversation"
	),
	UserLoadedChat = game:DefineFastString("RoactChatUserLoadedCounter", "RoactChatUserLoaded"),
}

RoactChatAnalytics.DiagCounters.ChatDetailsProfile = game:DefineFastString(
	"RoactChatNavigationChatDetailsProfileCounter",
	"RoactChatNavigationChatDetailsProfile"
)
RoactChatAnalytics.DiagCounters.ChatConversationProfile = game:DefineFastString(
	"RoactChatNavigationChatConversationProfileCounter",
	"RoactChatNavigationChatConversationProfile"
)

RoactChatAnalytics.NavigationEvents = {
	ChatDetailsProfile = "ChatDetailsProfile",
	ChatConversationProfile = "ChatConversationProfile",
}

local dict = {
	[RoactChatAnalytics.NavigationEvents.ChatConversationProfile] = {
		subpage = "peekView",
		page = "playerProfile",
		btn = "chatIcon",
	},
	[RoactChatAnalytics.NavigationEvents.ChatDetailsProfile] = {
		subpage = "peekView",
		page = "playerProfile",
		btn = "chatDetailsMenu",
	},
}

function RoactChatAnalytics.new(p, localUserId)
	assert(localUserId, "RoactChatAnalytics must be passed the ID of the local user")

	local self = {
		_diagImpl = p.Diag,
		_eventStreamImpl = p.EventStream,
		hasAlreadyFetchedOlderConversations = false,
		localUserId = localUserId,
	}
	setmetatable(self, RoactChatAnalytics)

	return self
end

function RoactChatAnalytics:userFetchedOlderConversations()
	if self.hasAlreadyFetchedOlderConversations then
		return
	end
	self.hasAlreadyFetchedOlderConversations = true

	local v = { uid = self.localUserId }
	self._eventStreamImpl:setRBXEventStream("roactChat", "userFetchedOlderConversations", v)

	local fetchedOlderConversation = RoactChatAnalytics.DiagCounters.FetchedOlderConversation
	self._diagImpl:reportCounter(fetchedOlderConversation, 1)
end

function RoactChatAnalytics:loadGameLinkCardInChat(cid, pid)
	local v = {
		uid = self.localUserId,
		cid = tostring(cid),
		pid = tostring(pid),
	}
	self._eventStreamImpl:setRBXEventStream("roactChat", "loadGameLinkCardInChat", v)
end

function RoactChatAnalytics:userLoadedChat()
	local v = { uid = self.localUserId }
	self._eventStreamImpl:setRBXEventStream("roactChat", "userLoadedChat", v)

	local userLoadedChat = RoactChatAnalytics.DiagCounters.UserLoadedChat
	self._diagImpl:reportCounter(userLoadedChat, 1)
end

function RoactChatAnalytics:navigate(key)
	assert(dict[key], "Invalid navigation option given")

	self._diagImpl:reportCounter(RoactChatAnalytics.DiagCounters[key], 1)
	self._eventStreamImpl:setRBXEventStream(
		"chat",
		"buttonClick",
		Cryo.Dictionary.join({ uid = self.localUserId }, dict[key])
	)
end

return RoactChatAnalytics