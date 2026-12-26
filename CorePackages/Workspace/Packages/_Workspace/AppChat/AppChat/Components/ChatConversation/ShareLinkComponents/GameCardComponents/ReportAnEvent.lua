local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local gamePlayIntent = require(parent.DiscoveryAnalytics).Events.gamePlayIntent

local function ReportAnEvent(data, kind: string, p)
	local v, v2

	if kind == "gamePlayIntent" then
		v2 = {
			conversationId = data.conversationId,
			rootPlaceId = data.placeId,
			joinAttemptId = data.joinAttemptId,
		}

		v = data.eventIngest
	else
		v2 = {
			conversationId = data.conversationId,
			placeId = data.placeId,
		}

		v = data.eventStream
	end

	if kind == "gamePlayIntent" then
		gamePlayIntent(v, p, {
			placeId = v2.rootPlaceId,
			rootPlaceId = tonumber(v2.rootPlaceId),
			conversationId = v2.conversationId,
			joinAttemptId = v2.joinAttemptId,
		})
	else
		v:setRBXEventStream(p, kind, v2)
	end
end

return ReportAnEvent