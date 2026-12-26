local Constants = require(script.Parent.Constants)

local function normalizeUnifiedGetCredentialsResponse(response)
	if typeof(response) ~= "table" then
		return response
	end

	if response.credentialType ~= nil or response.errorCode ~= nil then
		return response
	end

	if typeof(response.id) ~= "string" or typeof(response.response) ~= "table" then
		return response
	end

	return {
		credentialType = Constants.CredentialsTypes.FIDO2,
		response = response,
	}
end

return normalizeUnifiedGetCredentialsResponse