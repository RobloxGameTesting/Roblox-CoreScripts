local Constants = require(script.Parent.Constants)

local function getCredentialsTimeoutSeconds(value: number?)
	if typeof(value) ~= "number" or value <= 0 then
		return Constants.Defaults.CREDENTIALSPROTOCOL_GETCREDENTIALS_DEFAULTTIMEOUT
	end

	return value / 1000
end

return getCredentialsTimeoutSeconds