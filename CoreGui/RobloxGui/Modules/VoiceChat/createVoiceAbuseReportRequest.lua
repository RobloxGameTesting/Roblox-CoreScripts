local HttpService = game:GetService("HttpService")
local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)

local VoiceChatServiceManager = require(script.Parent.VoiceChatServiceManager)
local VoiceUsersByProximity = require(script.Parent.VoiceUsersByProximity)
local getSortedPlayers = VoiceUsersByProximity.getSortedPlayers

return function(object, p, data): string
	local player = object:GetPlayerByUserId(data.abuserUserId)
	local position

	if player and player.Character and player.Character.PrimaryPart then
		position = player.Character.PrimaryPart.Position
	end

	local data2 = #Cryo.Dictionary.values(p.participants)
	local data3 = 0

	if position then
		data3 = #getSortedPlayers(
			object,
			p,
			position,
			160,
			nil,
			player
		)
	end

	local mapped = Cryo.List.map(data.sortedPlayerListUserIds, function(sortedPlayerListUserId)
		return { data = tostring(sortedPlayerListUserId) }
	end)

	local value = {
		tags = {
			ENTRY_POINT = {
				valueList = {
					{ data = "in-experience" },
				},
			},

			SUBMITTER_USER_ID = {
				valueList = {
					{ data = tostring(data.localUserId) },
				},
			},

			REPORT_TARGET_USER_ID = {
				valueList = {
					{ data = tostring(data.abuserUserId) },
				},
			},

			REPORTED_ABUSE_CATEGORY = {
				valueList = {
					{ data = data.abuseReason },
				},
			},

			REPORTER_COMMENT = {
				valueList = {
					{ data = data.abuseComment },
				},
			},

			IS_PLACE_VOICE_ENABLED = {
				valueList = {
					{ data = "true" },
				},
			},

			VOICE_USER_IDS_FROM_CLIENT = { valueList = mapped },

			IN_EXP_MENU_OPENED_UNIX_MILLI = {
				valueList = {
					{ data = tostring(data.inExpMenuOpenedUnixMilli) },
				},
			},

			VOICE_CHANNEL_ID = {
				valueList = {
					{
						data = tostring(if game:GetEngineFeature("VoiceChatServiceExposesChannelId") then p.service:GetChannelId() else p.service:GetGroupId()),
					},
				},
			},

			VOICE_USER_COUNT = {
				valueList = {
					{ data = tostring(data2) },
				},
			},

			VOICE_IMPACTED_USER_COUNT = {
				valueList = {
					{ data = tostring(data3) },
				},
			},

			REPORTED_ABUSE_VECTOR = {
				valueList = {
					{ data = data.abuseVector },
				},
			},
		},
	}

	return HttpService:JSONEncode(value)
end