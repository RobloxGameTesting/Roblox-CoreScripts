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
local PostSendUserSignals = require(UserSignals.PostSendUserSignals)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppAddSessionIdToUserSignals = SharedFlags.FFlagLuaAppAddSessionIdToUserSignals
local FFlagLuaAppSupportInterestTagCatcher = SharedFlags.FFlagLuaAppSupportInterestTagCatcher

return function(callback, signalValue, signalEntity, signalValueType, signalType)
	if FFlagLuaAppSupportInterestTagCatcher then
		return PostSendUserSignals(callback, {
			{
				signalValue = signalValue,
				signalEntity = signalEntity,
				signalValueType = signalValueType,
				signalType = signalType,
			},
		})
	end

	local metadata
	if FFlagLuaAppAddSessionIdToUserSignals then
		metadata = SessionService:GetMetadata(
			SessionType.StructuralIdentifier.HomePageSessionInfo,
			SessionType.Metadata.HomePageSessionInfo.OmniSessionId
		)
	end

	local unixTimestampMillis = tostring(DateTime.now().UnixTimestampMillis)
	local text = string.format("%suser-signal-http-gateway/v1/user-signal/ingest", Url.APIS_URL)
	local postBody = HttpService:JSONEncode({
		userSignalEvents = {
			{
				signalValue = signalValue,
				timestampMs = unixTimestampMillis,
				signalValueType = signalValueType,
				signalEntity = signalEntity,
				signalType = signalType,
				omniSessionId = if FFlagLuaAppAddSessionIdToUserSignals then metadata else nil,
			},
		},
	})

	return callback(text, "POST", { postBody = postBody })
end