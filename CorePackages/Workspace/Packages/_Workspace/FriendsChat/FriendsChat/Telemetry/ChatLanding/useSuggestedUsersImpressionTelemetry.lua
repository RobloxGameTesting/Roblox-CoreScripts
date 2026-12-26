local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local ChatLandingTelemetryLayer = require(parent.AppChat.ChatLandingTelemetryLayer)
local ConversationListTrailingItems = require(parent.AppChat.ConversationListTrailingItems)
local useTelemetry = require(parent.AppChat.useTelemetry)

local SuggestedUsersTelemetryEvents = require(script.Parent.SuggestedUsersTelemetryEvents)

local function countSuggestedUsersBySource(current)
	local state = {
		friendRequestCount = 0,
		inServerCount = 0,
	}
	if current == nil then
		return state
	end
	for _, item in current do
		if item.kind == "suggestedUser" then
			if item.source == "friendRequest" then
				state.friendRequestCount += 1
			elseif item.source == "inServer" then
				state.inServerCount += 1
			end
		end
	end
	return state
end

local function useSuggestedUsersImpressionTelemetry(current)
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local ref = React.useRef(telemetry.emit)
	ref.current = telemetry.emit
	local ref2 = React.useRef(current)
	ref2.current = current
	local ref3 = React.useRef(false)

	return React.useCallback(function()
		if ref3.current then
			return
		end
		local state = countSuggestedUsersBySource(ref2.current)
		if state.friendRequestCount == 0 and state.inServerCount == 0 then
			return
		end
		ref3.current = true
		ref.current(SuggestedUsersTelemetryEvents.SuggestedUsersRendered, state)
	end, {})
end

return useSuggestedUsersImpressionTelemetry