local CorePackages = game:GetService("CorePackages")

local t = require(CorePackages.Packages.t)
local Constants = require(script.Parent.Parent.Constants)
local maybeAssert = require(script.Parent.maybeAssert)

local function validateMessageText(value)
	maybeAssert(t.string(value))

	if utf8.len(value) == nil then
		return false
	end

	local result = utf8.len(utf8.nfcnormalize(value))
	if result > Constants.MAX_MESSAGE_LENGTH then
		return false, result
	end

	return true
end

return validateMessageText