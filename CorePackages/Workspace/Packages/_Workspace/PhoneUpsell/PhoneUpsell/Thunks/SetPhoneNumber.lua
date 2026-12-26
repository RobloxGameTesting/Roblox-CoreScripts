local HttpService = game:GetService("HttpService")
local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local Promise = require(parent.Promise)
local PostSetPhone = require(PhoneUpsell.Http.Requests.PostSetPhone)
local AuthCommon = require(parent.AuthCommon)
local isStringPhone = AuthCommon.Utils.isStringPhone

return function(p, p2: string, p3: string, p4: string, p5: string?)
	return function()
		if not isStringPhone(p3 .. p4) then
			return Promise.reject({ PhoneRegexFailed = true })
		end

		return PostSetPhone(p, p2, p3, p4, p5):andThen(function(_)
			return Promise.resolve()
		end, function(err)
			local code = 0
			if err.Body then
				local decoded = HttpService:JSONDecode(err.Body)
				local err2 = decoded.errors[1]
				code = err2.code
			end
			return Promise.reject({
				ErrorCode = code,
				PhoneRegexFailed = false,
			})
		end)
	end
end