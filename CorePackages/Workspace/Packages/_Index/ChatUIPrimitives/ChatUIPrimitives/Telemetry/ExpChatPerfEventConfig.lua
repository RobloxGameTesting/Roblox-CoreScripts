local tabId
local v = {}
local v2 = {}

local eventTypes = {
	TTI = "TTI",
	Interval = "Interval",
}

local events = {
	ChatWindowMountTTI = "ChatWindowMountTTI",
	ChatWindowTabSwitchTTI = "ChatWindowTabSwitchTTI",
	MessageSendToWindowRenderInterval = "MessageSendToWindowRenderInterval",
	MessageReceiveToWindowRenderInterval = "MessageReceiveToWindowRenderInterval",
	ChatWindowScrollInterval = "ChatWindowScrollInterval",
}

local eventConfig = {
	[events.ChatWindowMountTTI] = {
		type = eventTypes.TTI,
		baseName = "ExpChat_ChatWindowMountTTI",
		canFinish = function(_): boolean
			return true
		end,
		onStart = function(_) end,
	},
	[events.ChatWindowTabSwitchTTI] = {
		type = eventTypes.TTI,
		baseName = "ExpChat_ChatWindowTabSwitchTTI",
		canFinish = function(p): boolean
			return (p and p.tabId) == tabId
		end,
		onStart = function(p)
			tabId = if p then p.tabId else nil
		end,
	},
	[events.MessageSendToWindowRenderInterval] = {
		type = eventTypes.Interval,
		name = "ExpChat_MessageSendToWindowRenderInterval",
		intervalMetrics = { "duration", "averageFPS", "longestFrameTime" },
		canStart = function(_): boolean
			local timestamp = v2.timestamp or 0
			return v2.id == nil or timestamp + 5 < os.clock()
		end,
		canFinish = function(p)
			return p and p.messageId == v2.id
		end,
		onStart = function(p)
			if p then
				v2 = {
					id = p.messageId,
					timestamp = os.clock(),
				}
			end
		end,
		onFinish = function(_)
			v2 = {}
		end,
	},
	[events.MessageReceiveToWindowRenderInterval] = {
		type = eventTypes.Interval,
		name = "ExpChat_MessageReceiveToWindowRenderInterval",
		intervalMetrics = { "duration", "averageFPS", "longestFrameTime" },
		canStart = function(_): boolean
			local timestamp = v.timestamp or 0
			return v.id == nil or timestamp + 5 < os.clock()
		end,
		canFinish = function(p)
			return p and p.messageId == v.id
		end,
		onStart = function(p)
			if p then
				v = {
					id = p.messageId,
					timestamp = os.clock(),
				}
			end
		end,
		onFinish = function(_)
			v = {}
		end,
	},
}
eventConfig[events.ChatWindowScrollInterval] = {
	type = eventTypes.Interval,
	name = "ExpChat_ChatWindowScrollInterval",
	intervalMetrics = { "averageFPS", "longestFrameTime" },
	canStart = function(): boolean
		return true
	end,
	canFinish = function(): boolean
		return true
	end,
	onStart = function() end,
	onFinish = function() end,
}

return {
	EventTypes = eventTypes,
	Events = events,
	EventConfig = eventConfig,
}