local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

local ArgCheck = require(parent.ArgCheck)
local Url = require(parent.Http).Url

local AbuseVector = require(GenericAbuseReporting.Enums.AbuseVector)

local FFlagAbuseReportInExpPlayerListV3 = require(parent.SharedFlags).FFlagAbuseReportInExpPlayerListV3
local FFlagAbuseReportSubmissionTargetV4 = require(parent.SharedFlags).FFlagAbuseReportSubmissionTargetV4

local defineFastFlag = game:DefineFastFlag("AbuseReportSubmissionLegacyChatV5", false)
local FFlagAbuseReportListTabsV6 = require(GenericAbuseReporting.Flags.FFlagAbuseReportListTabsV6)

local text = FFlagAbuseReportListTabsV6 and defineFastFlag and FFlagAbuseReportSubmissionTargetV4 and "&version=6"
	or defineFastFlag and FFlagAbuseReportSubmissionTargetV4 and "&version=5"
	or FFlagAbuseReportSubmissionTargetV4 and "&version=4"
	or FFlagAbuseReportInExpPlayerListV3 and "&version=3"
	or "&version=2"
return function(callback, p, value)
	ArgCheck.assert(p, "abuseVector is required")
	ArgCheck.isType(p, "string", "fetchConfigWithAttributes expects abuseVector as a string")

	local robloxLocaleId = LocalizationService.RobloxLocaleId

	local text2 = ""
	if value and next(value) ~= nil then
		local json = HttpService:JSONEncode(value)
		text2 = `&attributes={HttpService:UrlEncode(json)}`
	end

	local urlEncode = HttpService:UrlEncode(p)
	local httpServiceUrlEncode = HttpService:UrlEncode(robloxLocaleId)

	local text3 = `{Url.APIS_URL}abuse-reporting/v1/dynamic-config?abuseVector={urlEncode}&locale={httpServiceUrlEncode}&entryPoint=ua{text2}{text}`

	return callback(text3, "GET")
end