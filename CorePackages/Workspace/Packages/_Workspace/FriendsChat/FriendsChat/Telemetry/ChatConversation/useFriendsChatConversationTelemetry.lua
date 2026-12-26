local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local ChatConversationTelemetryEvents = require(parent.AppChat.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(parent.AppChat.ChatConversationTelemetryLayer)
local ConversationExitType = require(parent.AppChat.ConversationExitType)
local useTelemetry = require(parent.AppChat.useTelemetry)

local FFlagFriendsChatScreenExitLoadedMessageCount = require(FriendsChat.Flags.FFlagFriendsChatScreenExitLoadedMessageCount)

local function useFriendsChatConversationTelemetry(p)
	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local emit = telemetry.emit

	local ref = React.useRef(emit)
	ref.current = emit
	local ref2 = React.useRef(p.getLoadedMessageCount)
	ref2.current = p.getLoadedMessageCount

	local conversationId = p.conversationId

	React.useEffect(function()
		ref.current(ChatConversationTelemetryEvents.ScreenRendered, {
			loadedMessageCount = ref2.current(),
		})
	end, { conversationId })

	React.useEffect(function()
		return function()
			ref.current(ChatConversationTelemetryEvents.ScreenExit, {
				conversationExitType = ConversationExitType.Default,
				loadedMessageCount = if FFlagFriendsChatScreenExitLoadedMessageCount then ref2.current() else nil,
			})
		end
	end, {})

	local fireInfoButtonClicked = React.useCallback(function()
		ref.current(ChatConversationTelemetryEvents.ConversationInfoBtnClicked, {})
	end, {})

	return { fireInfoButtonClicked = fireInfoButtonClicked }
end

return useFriendsChatConversationTelemetry