local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local parent = InGameAssetReporting.Parent

local SceneAnalysis = require(InGameAssetReporting.Analysis.SceneAnalysis)
local GetHumanoidDescription = require(parent.GetHumanoidDescription)
local getHumanoidDescription = GetHumanoidDescription.getHumanoidDescription
local FFlagDropUnroutableMultiReportOptions = require(parent.SharedFlags).FFlagDropUnroutableMultiReportOptions

local HttpService = game:GetService("HttpService")

local v = {
	Variant = {
		IGARv1 = "IGARv1",
		IGARv3 = "IGARv3",
	},
}

function transformTargetPlayers(extractedPlayers, raycastCompletedCount: number)
	local result = {}
	if raycastCompletedCount == 0 then raycastCompletedCount = 1 end

	for _, extractedPlayer in ipairs(extractedPlayers) do
		local player = extractedPlayer.player
		local count = extractedPlayer.count
		local humanoidDescription, humanoidDescriptionStatus = getHumanoidDescription(player.UserId)
		table.insert(result, {
			userId = player.UserId,
			hitCount = count,
			hitPercentage = count / raycastCompletedCount,
			humanoidDescription = humanoidDescription,
			humanoidDescriptionStatus = humanoidDescriptionStatus,
		})
	end
	return result
end

function serializeTargetPlayersIntoTagValues(transformedTargetPlayers)
	local result = {}
	for _, value in ipairs(transformedTargetPlayers) do
		table.insert(result, { data = HttpService:JSONEncode(value) })
	end
	return result
end

local function fn(list)
	local result = {}
	for _, item in ipairs(list) do
		result[#result + 1] = { item.X, item.Y }
	end
	return result
end

local function fn2(p): boolean -- 1 equivalent call inferred from this helper
	local extractedAssets = p.extractedAssets
	return #extractedAssets.Image > 0
		or #extractedAssets.Mesh > 0
		or #extractedAssets.Model > 0
		or #extractedAssets.Package > 0
		or #extractedAssets.Text > 0
end

function buildReport(
	data: number,
	data2: string,
	data3,
	data4: string,
	data5: string,
	data6: string,
	list,
	p,
	p2: string?
): string?
	local value = {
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
					{ data = data4 },
				},
			},

			REPORTED_ABUSE_SURFACE = {
				valueList = {
					{ data = data5 },
				},
			},

			PLACE_ID = {
				valueList = {
					{ data = tostring(game.PlaceId) },
				},
			},

			REPORTER_COMMENT = {
				valueList = {
					{ data = data6 },
				},
			},

			REPORTED_ABUSE_VECTOR = {
				valueList = {
					{
						data = not FFlagDropUnroutableMultiReportOptions and data5 == "username" and "user_profile"
							or data5 == "text" and game:GetEngineFeature(
								"ExperienceStateCaptureExperienceChatSupport"
							) and "in-experience-text"
							or "multi",
					},
				},
			},

			VARIANT = {
				valueList = {
					{ data = v.Variant.IGARv1 },
				},
			},

			IGAR_REPORT_TARGET_ASSETS = {
				valueList = {
					{ data = HttpService:JSONEncode(data3.extractedAssets) },
				},
			},

			IGAR_EXTRACTION_STATS = {
				valueList = {
					{ data = HttpService:JSONEncode(data3.stats) },
				},
			},

			IGAR_ANNOTATION_COORDINATES = {
				valueList = {
					{ data = HttpService:JSONEncode(fn(list)) },
				},
			},
		},
	}

	if game:GetEngineFeature("ExperienceStateCaptureExperienceChatSupport") and #data3.extractedAssets.Text > 0 then
		value.tags.IGAR_REPORT_TARGET_IN_EXPERIENCE_TEXT = {
			valueList = {
				{ data = HttpService:JSONEncode(data3.extractedAssets.Text) },
			},
		}
	end

	if game:GetEngineFeature("DeltaFactoryCloneJobId") then
		value.tags.IGAR_REPORT_JOBID = {
			valueList = {
				{ data = HttpService:JSONEncode(game.JobId) },
			},
		}
	end

	if p and fn2(p) then -- inferred equivalent call
		value.tags.IGAR_REPORT_TARGET_GUI_ASSETS = {
			valueList = {
				{ data = HttpService:JSONEncode(p.extractedAssets) },
			},
		}

		if game:GetEngineFeature("ExperienceStateCaptureExperienceChatSupport") then
			value.tags.IGAR_REPORT_TARGET_GUI_IN_EXPERIENCE_TEXT = {
				valueList = {
					{ data = HttpService:JSONEncode(p.extractedAssets.Text) },
				},
			}
		end

		value.tags.IGAR_GUI_EXTRACTION_STATS = {
			valueList = {
				{ data = HttpService:JSONEncode(p.stats) },
			},
		}
	end

	if #data3.extractedPlayers > 0 then
		local transformedTargetPlayers = transformTargetPlayers(
			data3.extractedPlayers,
			data3.stats.raycastCompletedCount
		)
		local valueList = serializeTargetPlayersIntoTagValues(transformedTargetPlayers)
		value.tags.IGAR_REPORT_TARGET_PLAYERS = { valueList = valueList }

		if not FFlagDropUnroutableMultiReportOptions and data5 == "username" then
			value.tags.REPORT_TARGET_USER_ID = {
				valueList = {
					{ data = tostring(transformedTargetPlayers[1].userId) },
				},
			}
		end
	end

	if data2 then
		value.tags.SCREENSHOT_ID = {
			valueList = {
				{ data = data2 },
			},
		}
	end

	if p2 then
		value.tags.VARIANT.valueList[1].data = v.Variant.IGARv3 .. "-" .. p2
	end

	if not FFlagDropUnroutableMultiReportOptions and data5 == "username" and #data3.extractedPlayers == 0 then
		return nil
	end

	return HttpService:JSONEncode(value)
end

return buildReport