local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)
local AbuseCategory = require(GenericAbuseReporting.Enums.AbuseCategory)
local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)

local function getReportBody(data)
	local byTagKey = {}

	Dash.forEach(data.additionalReportTags or {}, function(additionalReportTag)
		if
			not additionalReportTag.tagKey
			or additionalReportTag.tagKey == ""
			or not additionalReportTag.tagValue
			or additionalReportTag.tagValue == ""
		then
			return
		end

		if byTagKey[additionalReportTag.tagKey] ~= nil then
			local entry = byTagKey[additionalReportTag.tagKey]
			byTagKey[additionalReportTag.tagKey] = entry .. "," .. additionalReportTag.tagValue
		else
			byTagKey[additionalReportTag.tagKey] = additionalReportTag.tagValue
		end
	end)

	return {
		abuseVector = data.abuseVector,
		category = data.formData.abuse_category or AbuseCategory.ABUSE_CATEGORY_INVALID,
		comment = data.formData.free_comment or "",
		submitterId = data.localPlayerUserId,
		targetIdStr = data.targetIdStr,
		targetType = data.abuseVector,

		custom = if next(byTagKey) ~= nil then byTagKey else nil,
	}
end

return getReportBody