local HttpService = game:GetService("HttpService")

local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local UrlBuilder = require(parent.UrlBuilder)
local FFlagFriendsCallingDebugTraceLua = require(parent.FriendsCalling.FFlagFriendsCallingDebugTraceLua)
local logFriendsCallingTelemetry = require(parent.FriendsCalling.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(parent.FriendsCalling.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(parent.FriendsCalling.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(parent.FriendsCalling.FriendsCallingTelemetrySurface)

local parseCallCard = require(script.Parent.parseCallCard)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local function getCallCard(callId: string, callback)
	local url = urlBuilder.new({
		base = UrlBase.APIS,
		path = "call/v2/get-call-card",
		query = { callId = callId },
	})()
	local internal = HttpService:RequestInternal({
		Headers = { Accept = "application/json" },
		Method = "GET",
		Url = url,
	})

	internal:Start(function(_, data)
		if data.StatusCode == 200 then
			if FFlagFriendsCallingDebugTraceLua then
				local success, result = pcall(function()
					return HttpService:JSONDecode(data.Body)
				end)

				local isString = success
					and typeof(result) == "table"
					and typeof(result.callCard) == "table"
					and typeof(result.callCard.status) == "string"
				if not isString then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.CallCard,
						FriendsCallingTelemetryEvent.CallCardRefreshDecodeFailed,
						FriendsCallingTelemetryEventType.Error,
						callId,
						{
							error = success and "invalid callCard" or tostring(result),
						}
					)
					return
				end
				callback(result)
			else
				callback(HttpService:JSONDecode(data.Body))
			end
		elseif FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.CallCard,
				FriendsCallingTelemetryEvent.CallCardRefreshFailed,
				FriendsCallingTelemetryEventType.Error,
				callId,
				{
					httpStatus = data.StatusCode,
					httpError = if data.HttpError ~= nil then tostring(data.HttpError) else nil,
					error = data.ErrorMessage,
				}
			)
		end
	end)
end

return getCallCard