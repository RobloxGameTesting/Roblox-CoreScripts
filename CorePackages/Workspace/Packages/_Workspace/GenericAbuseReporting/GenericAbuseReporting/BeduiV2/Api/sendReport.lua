local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local function sendReport(callback, p: string, value)
	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	if not success then
		warn("Failed to encode v1 report body")
		if FFlagAbuseReportImproveErrorEvents then
			return Promise.reject("Failed to encode v1 report body")
		end
	end
	return callback(Url.APIS_URL .. p, "POST", { postBody = result })
end

return sendReport