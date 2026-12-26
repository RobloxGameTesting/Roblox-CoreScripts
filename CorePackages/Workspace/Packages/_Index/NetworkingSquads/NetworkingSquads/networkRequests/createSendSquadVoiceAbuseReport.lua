local NetworkingSquads = script:FindFirstAncestor("NetworkingSquads")
local parent = NetworkingSquads.Parent

local Cryo = require(parent.Cryo)
local Url = require(parent.Http).Url
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("SendSquadVoiceAbuseReport", function(callback, voiceChannelId)
		assert(voiceChannelId.voiceChannelId, "Missing voiceChannelId")

		local mapped = Cryo.List.map(voiceChannelId.voiceUserIds, function(voiceUserId)
			return { data = tostring(voiceUserId) }
		end)

		local tags = {
			ENTRY_POINT = { valueList = { { data = "party" } } },
			SUBMITTER_USER_ID = { valueList = { { data = voiceChannelId.submitterUserId } } },
			REPORT_TARGET_USER_ID = { valueList = { { data = voiceChannelId.abuserUserId } } },
			REPORTED_ABUSE_CATEGORY = { valueList = { { data = voiceChannelId.abuseReason } } },
			REPORTER_COMMENT = { valueList = { { data = voiceChannelId.abuseComment } } },
			IS_PLACE_VOICE_ENABLED = { valueList = { { data = "true" } } },
			VOICE_USER_IDS_FROM_CLIENT = { valueList = mapped },
			IN_EXP_MENU_OPENED_UNIX_MILLI = {
				valueList = { { data = tostring(math.floor(voiceChannelId.reportBeginTimestampMs)) } },
			},
			VOICE_CHANNEL_ID = { valueList = { { data = voiceChannelId.voiceChannelId } } },
			VOICE_USER_COUNT = { valueList = { { data = tostring(voiceChannelId.voiceUserCount) } } },
			VOICE_IMPACTED_USER_COUNT = { valueList = { { data = "0" } } },
			REPORTED_ABUSE_VECTOR = { valueList = { { data = "voice" } } },
		}
		return callback(Url.APIS_URL)
			:path("abuse-reporting")
			:path("v2")
			:path("abuse-report")
			:body({ tags = tags })
	end)
	return post
end