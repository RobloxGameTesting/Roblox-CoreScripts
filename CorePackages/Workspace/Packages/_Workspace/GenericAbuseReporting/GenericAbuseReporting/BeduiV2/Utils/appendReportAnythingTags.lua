local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")

local GetFFlagReportAnythingEnableAdReport = require(parent.SharedFlags).GetFFlagReportAnythingEnableAdReport

local function transformVectorArray(convexHull)
	local result = {}
	for _, item in ipairs(convexHull) do
		result[#result + 1] = { item.X, item.Y }
	end
	return result
end

local function transformIdentifiedAds(identifiedAds)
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

local function transformIdentifiedAvatars(identifiedAvatars)
	local states = {}

	for userId, identifiedAvatar in pairs(identifiedAvatars) do
		local state = {
			userId = tostring(userId),
			distance = identifiedAvatar.distance,
			boundingBox = {
				minX = identifiedAvatar.boundingBox.min.X,
				minY = identifiedAvatar.boundingBox.min.Y,
				maxX = identifiedAvatar.boundingBox.max.X,
				maxY = identifiedAvatar.boundingBox.max.Y,
			},
			hitRate = identifiedAvatar.hitRate,
			convexHull = transformVectorArray(identifiedAvatar.convexHull),
		}

		if identifiedAvatar.pointProcessingStats ~= nil then
			state.pointProcessingStats = {
				if identifiedAvatar.pointProcessingStats.wasSkipped then 1 else 0,
				identifiedAvatar.pointProcessingStats.total,
				identifiedAvatar.pointProcessingStats.offScreenDiscardCount,
				identifiedAvatar.pointProcessingStats.tooCloseDiscardCount,
			}
		end

		states[#states + 1] = state
	end

	return states
end

local function hasIdentifiedAvatars(identificationResults): boolean -- 1 equivalent call inferred from this helper
	for _ in pairs(identificationResults.identifiedAvatars) do
		return true
	end
	return false
end

local function hasIdentifiedAds(identificationResults): boolean -- 1 equivalent call inferred from this helper
	for _ in pairs(identificationResults.identifiedAds) do
		return true
	end
	return false
end

local function appendReportAnythingTags(state, p)
	if not p then
		return state
	end

	local identificationResults = p.identificationResults
	if hasIdentifiedAvatars(identificationResults) then -- inferred equivalent call
		state.IDENTIFIED_AVATARS = {
			valueList = {
				{
					data = HttpService:JSONEncode(transformIdentifiedAvatars(identificationResults.identifiedAvatars)),
				},
			},
		}
	end

	if identificationResults.avatarIDStats then
		state.AVATAR_ID_STATS = {
			valueList = {
				{ data = HttpService:JSONEncode(identificationResults.avatarIDStats) },
			},
		}
	end

	if GetFFlagReportAnythingEnableAdReport() then
		if hasIdentifiedAds(identificationResults) then -- inferred equivalent call
			state.IDENTIFIED_ADS = {
				valueList = {
					{
						data = HttpService:JSONEncode(transformIdentifiedAds(identificationResults.identifiedAds)),
					},
				},
			}
		end

		if identificationResults.adIDStats then
			state.AD_ID_STATS = {
				valueList = {
					{ data = HttpService:JSONEncode(identificationResults.adIDStats) },
				},
			}
		end
	end

	if #p.screenshotId > 0 then
		state.SCREENSHOT_ID = {
			valueList = {
				{ data = p.screenshotId },
			},
		}
	end

	return state
end

return { appendReportAnythingTags = appendReportAnythingTags }