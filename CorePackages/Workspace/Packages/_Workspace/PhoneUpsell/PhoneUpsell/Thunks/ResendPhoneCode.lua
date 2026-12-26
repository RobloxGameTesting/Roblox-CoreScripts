local HttpService = game:GetService("HttpService")
local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local Promise = require(parent.Promise)
local PostResendPhoneCode = require(PhoneUpsell.Http.Requests.PostResendPhoneCode)

return function(p)
	return function()
		return PostResendPhoneCode(p):andThen(function(_)
			return Promise.resolve()
		end, function(err)
			local code = 0
			if err.Body then
				local decoded = HttpService:JSONDecode(err.Body)
				local err2 = decoded.errors[1]
				code = err2.code
			end
			return Promise.reject({ ErrorCode = code })
		end)
	end
end