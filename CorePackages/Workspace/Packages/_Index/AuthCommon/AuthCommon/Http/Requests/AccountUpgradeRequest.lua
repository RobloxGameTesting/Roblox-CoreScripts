local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local HttpService = game:GetService("HttpService")

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, data)
	local urlBuilder = UrlBuilder.fromString("auth:v1/account/upgrade")

	local postBody = HttpService:JSONEncode({
		upgradeType = data.upgradeType,
		username = data.username,

		password = if data.password ~= "" then data.password else nil,

		birthday = if data.birthday ~= "" then data.birthday else nil,

		email = if data.email ~= "" then data.email else nil,

		gender = data.gender,
		agreementIds = data.agreementIds,
	})

	return callback(
		urlBuilder(),
		"POST",
		{
			postBody = postBody,
			maxRetryCount = 0,
			headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}
	)
end