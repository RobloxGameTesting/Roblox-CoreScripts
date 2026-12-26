local parent = script.Parent

local types = require(parent.types)

local AbuseReport = {}

function AbuseReport.request(p, submitterId: number, category: string, comment: string)
	return {
		abuseVector = "ad_v2",
		targetType = "ad_v2",
		category = category,
		comment = comment,
		submitterId = submitterId,
		targetIdStr = p.trackingData.encryptedAdTrackingData,
	}
end

return AbuseReport