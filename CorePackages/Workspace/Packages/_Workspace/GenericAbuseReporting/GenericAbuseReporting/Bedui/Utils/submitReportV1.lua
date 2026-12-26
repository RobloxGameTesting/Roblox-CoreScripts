local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")

local Url = require(parent.Http).Url

local function submitReportV1(callback, value)
	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	if not success then
		warn("Failed to encode v1 report body")
	end
	return callback(Url.APIS_URL .. "abuse-reporting/v1/abuse-report", "POST", { postBody = result })
end

return submitReportV1