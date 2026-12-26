local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent
local ExpChatShared = require(parent.ExpChatShared)
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled
local FFlagEnableChatReportingTextChannelTag = require(parent.SharedFlags).FFlagEnableChatReportingTextChannelTag

local defineFastFlag = game:DefineFastFlag("ChangePresetTagName", false)

local v = {
	Variant = { CLRv1 = "CLRv1" },
}

function buildReport(
	data: number,
	data2: string,
	data3: string,
	data4: string,
	data5: string?,
	data6: string?,
	data7: string?,
	data8: string?
)
	local report = {
		tags = {
			ENTRY_POINT = {
				valueList = {
					{ data = "in-experience" },
				},
			},

			SUBMITTER_USER_ID = {
				valueList = {
					{ data = tostring(data) },
				},
			},

			REPORTED_ABUSE_CATEGORY = {
				valueList = {
					{ data = data3 },
				},
			},

			REPORTER_COMMENT = {
				valueList = {
					{ data = data4 },
				},
			},

			REPORTED_ABUSE_VECTOR = {
				valueList = {
					{ data = "chat" },
				},
			},

			REPORT_TARGET_USER_ID = {
				valueList = {
					{ data = data2 },
				},
			},

			VARIANT = {
				valueList = {
					{ data = v.Variant.CLRv1 },
				},
			},
		},
	}

	if data5 then
		report.tags.REPORT_TARGET_MESSAGE_ID = {
			valueList = {
				{ data = data5 },
			},
		}
	end

	if FFlagExpChatPresetChatEnabled and data6 and data6 ~= "" then
		if defineFastFlag then
			report.tags.PRESET_ID = {
				valueList = {
					{ data = data6 },
				},
			}
		else
			report.tags.REPORT_TARGET_PRESET_ID = {
				valueList = {
					{ data = data6 },
				},
			}
		end
		if data7 and data7 ~= "" then
			if defineFastFlag then
				report.tags.PRESET_CHAT_VERSION = {
					valueList = {
						{ data = data7 },
					},
				}
			else
				report.tags.REPORT_TARGET_PRESET_VERSION = {
					valueList = {
						{ data = data7 },
					},
				}
			end
		end
	end

	if FFlagEnableChatReportingTextChannelTag then
		report.tags.IN_GAME_CHAT_TEXT_CHANNEL = {
			valueList = {
				{ data = data8 or "RBXGlobal" },
			},
		}
	end

	return report
end

return buildReport