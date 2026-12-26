local HttpService = game:GetService("HttpService")
local SessionService = game:GetService("SessionService")

local UserSignals = script:FindFirstAncestor("UserSignals")
local parent = UserSignals.Parent

local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SessionType = RobloxAppSessionization.SessionType

local Http = require(parent.Http)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local Url = Http.Url
local UserSignalTypes = require(UserSignals.UserSignalTypes)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppAddSessionIdToUserSignals = SharedFlags.FFlagLuaAppAddSessionIdToUserSignals

return function(callback, items)
	local metadata
	if FFlagLuaAppAddSessionIdToUserSignals then
		metadata = SessionService:GetMetadata(
			SessionType.StructuralIdentifier.HomePageSessionInfo,
			SessionType.Metadata.HomePageSessionInfo.OmniSessionId
		)
	end

	local unixTimestampMillis = tostring(DateTime.now().UnixTimestampMillis)
	local userSignalEvents = {}
	for _, item in items do
		table.insert(userSignalEvents, {
			signalValue = item.signalValue,
			timestampMs = unixTimestampMillis,
			signalValueType = item.signalValueType,
			signalEntity = item.signalEntity,
			signalType = item.signalType,
			omniSessionId = metadata,
		})
	end

	local text = string.format("%suser-signal-http-gateway/v1/user-signal/ingest", Url.APIS_URL)
	local postBody = HttpService:JSONEncode({ userSignalEvents = userSignalEvents })

	return callback(text, "POST", { postBody = postBody })
end