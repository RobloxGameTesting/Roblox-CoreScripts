local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")

local TnSAvatarIdentification = require(CorePackages.Workspace.Packages.TnSAvatarIdentification)
local TnSAdIdentification = require(CorePackages.Workspace.Packages.TnSAdIdentification)

local HttpService = game:GetService("HttpService")

local getAvatarsForPoint = TnSAvatarIdentification.AvatarIdentification.getAvatarsForPoint
local getAvatarsForRegion = TnSAvatarIdentification.AvatarIdentification.getAvatarsForRegion

local getAdsForPoint = TnSAdIdentification.AdIdentification.getAdsForPoint

local GetFFlagReportAnythingEnableAdReport = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagReportAnythingEnableAdReport

local GetFFlagGetHumanoidDescription = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagGetHumanoidDescription
local GetFFlagRAEnableCircleRegion = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagRAEnableCircleRegion

local GetFFlagGetHumanoidDescriptionUpdatesV2E = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagGetHumanoidDescriptionUpdatesV2E

local getHumanoidDescription = require(AbuseReportMenu.ReportAnything.Utility.GetHumanoidDescription).getHumanoidDescription
local Types = require(AbuseReportMenu.Components.Types)
local ReportAnythingAnalytics = require(AbuseReportMenu.ReportAnything.Utility.ReportAnythingAnalytics)

local constants = {
	Variant = {
		CS = "ra/cs",
		Sampling = "ra/sampling",
		E1 = "ra/e1",
		E2 = "ra/e2",
		E3 = "ra/e3",
		NM = "ra/nm",
		Unknown = "ra/unknown",
	},
}

local function fn(list)
	local result = {}
	for _, item in ipairs(list) do
		result[#result + 1] = { item.X, item.Y }
	end
	return result
end

local function fn2(identifiedAds)
	local result = {}
	for _, identifiedAd in pairs(identifiedAds) do
		result[#result + 1] = {
			assetId = identifiedAd.assetId,
			distance = identifiedAd.distance,
			boundingBox = {
				minX = identifiedAd.boundingBox.min.X,
				minY = identifiedAd.boundingBox.min.Y,
				maxX = identifiedAd.boundingBox.max.X,
				maxY = identifiedAd.boundingBox.max.Y,
			},
			adUnitName = identifiedAd.adUnitName,
			encryptedAdTrackingData = identifiedAd.encryptedAdTrackingData,
			encryptionMetadata = identifiedAd.encryptionMetadata,
		}
	end

	return result
end

local function fn3(identifiedAvatars)
	local result = {}

	for userId, identifiedAvatar in pairs(identifiedAvatars) do
		result[#result + 1] = {
			userId = tostring(userId),
			distance = identifiedAvatar.distance,
			boundingBox = {
				minX = identifiedAvatar.boundingBox.min.X,
				minY = identifiedAvatar.boundingBox.min.Y,
				maxX = identifiedAvatar.boundingBox.max.X,
				maxY = identifiedAvatar.boundingBox.max.Y,
			},
			hitRate = identifiedAvatar.hitRate,
			convexHull = fn(identifiedAvatar.convexHull),
		}

		if identifiedAvatar.pointProcessingStats ~= nil then
			result[#result].pointProcessingStats = {
				if identifiedAvatar.pointProcessingStats.wasSkipped then 1 else 0,
				identifiedAvatar.pointProcessingStats.total,
				identifiedAvatar.pointProcessingStats.offScreenDiscardCount,
				identifiedAvatar.pointProcessingStats.tooCloseDiscardCount,
			}
		end
	end

	return result
end

local function fn4(userId: number, data) -- 3 equivalent calls inferred from this helper
	local humanoidDescription, v

	if GetFFlagGetHumanoidDescriptionUpdatesV2E() then
		local identifiedAvatar = data.identificationResults.identifiedAvatars[userId]
		if
			identifiedAvatar
			and identifiedAvatar.humanoidDescription
			and identifiedAvatar.humanoidDescriptionStatus == "OK"
		then
			humanoidDescription = identifiedAvatar.humanoidDescription
			v = identifiedAvatar.humanoidDescriptionStatus
		else
			humanoidDescription, v = getHumanoidDescription(userId)
		end
	else
		humanoidDescription, v = getHumanoidDescription(userId)
	end

	return humanoidDescription, v
end

local function interpretAnnotations(data)
	local foundKeySet = {}
	local foundKeySet2 = {}

	local players = {}
	local identifiedAds = {}
	for _, annotationPoint in ipairs(data.annotationPoints) do
		local minDistance = math.huge
		local foundKey

		local avatars
		if GetFFlagRAEnableCircleRegion() then
			avatars = getAvatarsForRegion(
				data.identificationResults.identifiedAvatars,
				annotationPoint,
				data.annotationCircleRadius,
				data.annotationAreaWidth,
				data.annotationAreaHeight
			)
		else
			avatars = getAvatarsForPoint(data.identificationResults.identifiedAvatars, annotationPoint)
		end

		for k, _ in pairs(avatars) do
			local distance = data.identificationResults.identifiedAvatars[k].distance
			if distance < minDistance then
				minDistance = distance
				foundKey = k
			end
		end

		local foundKey2

		if GetFFlagReportAnythingEnableAdReport() then
			local ads = getAdsForPoint(data.identificationResults.identifiedAds, annotationPoint)
			local minDistance2 = math.huge
			for k, _ in pairs(ads) do
				local distance = data.identificationResults.identifiedAds[k].distance
				if distance < minDistance2 then
					minDistance2 = distance
					foundKey2 = k
				end
			end
		end

		if foundKey ~= nil and not foundKeySet[foundKey] then
			foundKeySet[foundKey] = true
			players[#players + 1] = data.identificationResults.identifiedAvatars[foundKey].player
		elseif GetFFlagReportAnythingEnableAdReport() and foundKey2 ~= nil and not foundKeySet2[foundKey2] then
			foundKeySet2[foundKey2] = true
			identifiedAds[#identifiedAds + 1] = data.identificationResults.identifiedAds[foundKey2]
		end
	end

	return players, identifiedAds
end

local function fn5(data, _, value)
	local found = false

	for _, _ in pairs(data.identificationResults.identifiedAvatars) do
		found = true
		break
	end

	local found2 = false

	if GetFFlagReportAnythingEnableAdReport() then
		for _, _ in pairs(data.identificationResults.identifiedAds) do
			found2 = true
			break
		end
	end

	if found then
		value.tags.IDENTIFIED_AVATARS = {
			valueList = {
				{
					data = HttpService:JSONEncode(fn3(data.identificationResults.identifiedAvatars)),
				},
			},
		}
	end

	if data.identificationResults.avatarIDStats then
		value.tags.AVATAR_ID_STATS = {
			valueList = {
				{ data = HttpService:JSONEncode(data.identificationResults.avatarIDStats) },
			},
		}
	end

	if found2 and GetFFlagReportAnythingEnableAdReport() then
		value.tags.IDENTIFIED_ADS = {
			valueList = {
				{ data = HttpService:JSONEncode(fn2(data.identificationResults.identifiedAds)) },
			},
		}
	end

	if data.identificationResults.adIDStats and GetFFlagReportAnythingEnableAdReport() then
		value.tags.AD_ID_STATS = {
			valueList = {
				{ data = HttpService:JSONEncode(data.identificationResults.adIDStats) },
			},
		}
	end

	if #data.screenshotId > 0 then
		value.tags.SCREENSHOT_ID = {
			valueList = {
				{ data = data.screenshotId },
			},
		}
	end

	if #data.annotationPoints > 0 then
		value.tags.RA_ANNOTATION_POINTS = {
			valueList = {
				{ data = HttpService:JSONEncode(fn(data.annotationPoints)) },
			},
		}
	end

	value.tags.RA_ANNOTATION_OPTION_SEEN = {
		valueList = {
			{ data = tostring(data.annotationOptionSeen) },
		},
	}

	value.tags.RA_ANNOTATION_PAGE_SEEN = {
		valueList = {
			{ data = tostring(data.annotationPageSeen) },
		},
	}
end

local function buildExperienceReportRequest(data, data2, body): string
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

			REPORTED_ABUSE_CATEGORY = {
				valueList = {
					{ data = data.abuseReason },
				},
			},

			PLACE_ID = {
				valueList = {
					{ data = tostring(data.placeId) },
				},
			},

			REPORTER_COMMENT = {
				valueList = {
					{ data = data.abuseComment },
				},
			},

			REPORTED_ABUSE_VECTOR = {
				valueList = {
					{ data = "place" },
				},
			},

			IN_EXP_MENU_ENTRY_POINT = {
				valueList = {
					{ data = data.menuEntryPoint },
				},
			},

			VARIANT = {
				valueList = {
					{ data = data.variant or constants.Variant.CS },
				},
			},
		},
	}

	local _, identifiedAds = interpretAnnotations(data2)
	fn5(data2, body, value)

	if #identifiedAds > 0 and GetFFlagReportAnythingEnableAdReport() then
		value.tags.REPORT_TARGET_ADS = {
			valueList = {
				{ data = HttpService:JSONEncode(fn2(identifiedAds)) },
			},
		}
	end

	return HttpService:JSONEncode(value)
end

local function buildOtherReportRequest(data, data2, body)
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

			REPORTED_ABUSE_VECTOR = {
				valueList = {
					{ data = "avatar" },
				},
			},

			IN_EXP_MENU_ENTRY_POINT = {
				valueList = {
					{ data = data.menuEntryPoint },
				},
			},

			VARIANT = {
				valueList = {
					{ data = data.variant or constants.Variant.Unknown },
				},
			},
		},
	}

	local players = interpretAnnotations(data2)
	fn5(data2, body, value)

	if #players > 0 then
		local userId = tostring(players[1].UserId)
		local userIds = {}
		for _, player in ipairs(players) do
			userIds[#userIds + 1] = tostring(player.UserId)
		end

		if GetFFlagGetHumanoidDescription() then
			local humanoidDescription, data3 = fn4(players[1].UserId, data2) -- inferred equivalent call

			value.tags.REPORT_TARGET_HUMANOID_DESCRIPTION = {
				valueList = {
					{ data = HttpService:JSONEncode(humanoidDescription) },
				},
			}

			value.tags.REPORT_TARGET_HUMANOID_DESCRIPTION_STATUS = {
				valueList = {
					{ data = data3 },
				},
			}

			local value2 = {}
			for _, player in ipairs(players) do
				local humanoidDescription2, outputMessage = fn4(player.UserId, data2) -- inferred equivalent call

				value2[#value2 + 1] = {
					humanoidDescription = humanoidDescription2,
					outputMessage = outputMessage,
				}
			end

			value.tags.RA_ALL_ANNOTATED_HUMANOID_DESCRIPTIONS = {
				valueList = {
					{ data = HttpService:JSONEncode(value2) },
				},
			}
		end

		value.tags.REPORT_TARGET_USER_ID = {
			valueList = {
				{ data = tostring(userId) },
			},
		}
		value.tags.RA_ALL_ANNOTATED_USER_IDS = {
			valueList = {
				{ data = HttpService:JSONEncode(userIds) },
			},
		}
	elseif data.formSelectedAbuserUserId then
		if GetFFlagGetHumanoidDescription() then
			local humanoidDescription, data3 = fn4(data.formSelectedAbuserUserId, data2) -- inferred equivalent call

			value.tags.REPORT_TARGET_HUMANOID_DESCRIPTION = {
				valueList = {
					{ data = HttpService:JSONEncode(humanoidDescription) },
				},
			}

			value.tags.REPORT_TARGET_HUMANOID_DESCRIPTION_STATUS = {
				valueList = {
					{ data = data3 },
				},
			}
		end

		value.tags.REPORT_TARGET_USER_ID = {
			valueList = {
				{ data = tostring(data.formSelectedAbuserUserId) },
			},
		}
	end

	if game:GetEngineFeature("WHAM2165") then
		return value
	end
	return HttpService:JSONEncode(value)
end

return {
	buildExperienceReportRequest = buildExperienceReportRequest,
	buildOtherReportRequest = buildOtherReportRequest,
	interpretAnnotations = interpretAnnotations,
	Constants = constants,
}