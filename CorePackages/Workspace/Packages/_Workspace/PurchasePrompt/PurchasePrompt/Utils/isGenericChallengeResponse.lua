local parent = script.Parent.Parent
local GetFFlagEnablePerformPurchaseGCSHandling = require(parent.Flags.GetFFlagEnablePerformPurchaseGCSHandling)

function isGenericChallengeResponse(text)
	if type(text) ~= "string" then
		return false
	end

	return GetFFlagEnablePerformPurchaseGCSHandling()
		and text:match("rblx%-challenge%-response") ~= nil
		and text:match("rblx%-challenge%-id") ~= nil
		and text:match("rblx%-challenge%-metadata") ~= nil
		and text:match("rblx%-challenge%-type") ~= nil
end

return isGenericChallengeResponse