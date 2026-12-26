local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")

local AbuseReportBeduiTypes = require(GenericAbuseReporting.Bedui.Provider.AbuseReportBeduiTypes)

local function createTextWithLinks(text: string, dict)
	if dict == nil then
		return text
	end

	local text2 = text
	for match in string.gmatch(text, "{%S+}") do
		local text3 = string.sub(match, 2, #match - 1)
		if dict[text3] then
			text2 = string.gsub(text2, match, dict[text3].label)
		end
	end
	return text2
end

return createTextWithLinks