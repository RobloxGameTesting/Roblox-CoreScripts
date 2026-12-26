local LogReporting = script:FindFirstAncestor("LogReporting")
local parent = LogReporting.Parent

local FFlagEnableLuaLogReporterMultipleLogs = require(parent.SharedFlags).FFlagEnableLuaLogReporterMultipleLogs
local base64 = require(parent.AuthCommon).Utils.Base64

local random = Random.new()

local function generateHexString(count)
	local hexString = ""
	for _ = 1, count do
		local integer = random:NextInteger(1, 16)
		hexString ..= string.sub("0123456789abcdef", integer, integer)
	end
	return hexString
end

local function setHexStringSeed(seed) -- 1 equivalent call inferred from this helper
	random = Random.new(seed)
end

local function generateLogMetadata(p: number, placeId: number, voiceEnabled: boolean, omitUserId: boolean?)
	setHexStringSeed(math.floor(tick() * 1000 + p)) -- inferred equivalent call

	if omitUserId then
		random = Random.new()
	end

	local reportId = generateHexString(10)
	local uuid = string.format(
		"%s-%s-%s-%s-%s",
		generateHexString(8),
		generateHexString(4),
		generateHexString(4),
		generateHexString(4),
		generateHexString(12)
	)
	local hexString = generateHexString(64)

	local attributes = ({})
	attributes.reportId = reportId
	if not omitUserId then
		attributes.userId = p and tostring(p) or ""
	end

	attributes.placeId = tostring(placeId)
	attributes.voiceEnabled = voiceEnabled

	local url = string.format(
		"https://console.backtrace.rbx.com/p/LogReports/debug?time=all&filters=%s",
		base64.Encode('[["reportId","equal","' .. reportId .. '"]]'):sub(0, -2)
	)

	return {
		url = url,
		reportId = reportId,
		fingerprint = base64.Encode(hexString):sub(0, -2),

		uuid = uuid,
		desc = "clientDump",
		attributes = attributes,
	}
end

local function reportDeviceLogs(object, p: number, placeId: number, voiceEnabled: boolean, p2)
	local logMetadata = generateLogMetadata(p, placeId, voiceEnabled, p2 and p2.omitUserId)

	if FFlagEnableLuaLogReporterMultipleLogs and game:GetEngineFeature("LogReporterMultipleLogs") then
		object:ReportMultipleLogs(
			logMetadata.fingerprint,
			logMetadata.uuid,
			logMetadata.desc,
			logMetadata.attributes,
			{},
			2
		)
	else
		object:ReportLog(logMetadata.fingerprint, logMetadata.uuid, logMetadata.desc, logMetadata.attributes, {})
	end

	return {
		url = logMetadata.url,
		reportId = logMetadata.reportId,
	}
end

return reportDeviceLogs