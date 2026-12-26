local UserAgreements = script:FindFirstAncestor("UserAgreements")
local parent = UserAgreements.Parent

local Url = require(parent.Http).Url
local Logger = require(parent.Loggers).Logger
local logger = Logger.new(Logger, "UserAgreements")

local UserAgreementsCounterNames = require(script.Parent.UserAgreementsCounterNames)

game:DefineFastInt("LuaFetchUpdatedUserAgreementsErrorsThrottling", 10000)

return function(callback, p)
	local url = Url.APIS_URL .. "user-agreements/v1/agreements-resolution-signup/Web"
	return callback(url, "GET"):andThen(function(p)
		if p.responseCode ~= 200 then
			return
		end

		return p.responseBody
	end, function(data)
		logger:warning(
			string.format(
				"Url: %s, Status: %s, isJSONValid: %s",
				url,
				tostring(data.HttpError),
				tostring(data.isJSONValid)
			)
		)
		if p then
			p.Diag:reportCounter(UserAgreementsCounterNames.FetchAgreementsHttpRequestFailure, 1)
			p.InfluxDb:reportSeries(script.Name, {
				url = url,
				statusCode = data.StatusCode,
				errorMessage = data.Body,
			}, game:GetFastInt("LuaFetchUpdatedUserAgreementsErrorsThrottling"))
		end
	end)
end