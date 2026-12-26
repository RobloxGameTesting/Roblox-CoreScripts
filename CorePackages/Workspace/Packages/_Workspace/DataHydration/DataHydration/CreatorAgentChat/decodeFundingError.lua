local model = require(script.Parent.Types.model)
local AcpProtocol = require(script.Parent.Acp.AcpProtocol)

local function isAmount(robux): boolean -- 2 equivalent calls inferred from this helper
	return typeof(robux) == "number" and robux >= 0 and robux <= 9007199254740991
end

local function decodeFundingError(object)
	if typeof(object) ~= "table" or object.code ~= AcpProtocol.ErrorCodes.OutOfCredits then
		return nil, nil
	end

	local message = object.message
	if message == "FreeTrialExhausted" then
		return message, nil
	end
	if message ~= "InsufficientRobuxBalance" and message ~= "DailyLimitReached" then
		return nil, nil
	end

	local data = object.data

	if
		typeof(data) ~= "table"
		or data.model ~= "default" and data.model ~= "advanced"
		or not isAmount(data.requiredRobux) -- inferred equivalent call
		or not isAmount(data.availableRobux) -- inferred equivalent call
	then
		return message, nil
	end

	return message, {
		model = data.model,
		requiredRobux = data.requiredRobux,
		availableRobux = data.availableRobux,
	}
end

return decodeFundingError