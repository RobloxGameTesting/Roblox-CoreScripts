local BuildExperience = script:FindFirstAncestor("BuildExperience")

local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local dict = {
	mode = "SERVER_QUEUE_MODE",
	enqueued = "SERVER_QUEUE_ENQUEUED",
	edited = "SERVER_QUEUE_EDITED",
	removed = "SERVER_QUEUE_REMOVED",
	reordered = "SERVER_QUEUE_REORDERED",
	sent = "SERVER_QUEUE_SENT",
	send_now = "SERVER_QUEUE_SEND_NOW",
	paused = "SERVER_QUEUE_PAUSED",
	resumed = "SERVER_QUEUE_RESUMED",
	claim_conflict = "SERVER_QUEUE_CLAIM_CONFLICT",
	unavailable = "SERVER_QUEUE_UNAVAILABLE",
	abandoned = "SERVER_QUEUE_ABANDONED",
	send_now_gave_up = "SERVER_QUEUE_SEND_NOW_GAVE_UP",
	outbox_dropped = "SERVER_QUEUE_OUTBOX_DROPPED",
}

local set = {
	text = true,
	prompt = true,
	content = true,
	body = true,
	message = true,
}

local function createServerQueueTelemetry(data)
	local send = data.send or sendBuildExperienceEvent

	return {
		track = function(key: string, items)
			local entry = dict[key]
			if entry == nil then
				return
			end
			local texts = {}
			if items ~= nil then
				for text, item in items do
					if set[string.lower(text)] ~= true then
						texts[text] = tostring(item)
					end
				end
			end
			local v = {
				universeId = data.universeId,
				placeId = data.placeId,
				conversationId = data.conversationId(),
			}
			send(entry, v, if next(texts) ~= nil then texts else nil)
		end,
	}
end

return createServerQueueTelemetry