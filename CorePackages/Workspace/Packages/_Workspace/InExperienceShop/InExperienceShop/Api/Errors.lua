local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)

local function networkError(message: string, cause) -- 1 equivalent call inferred from this helper
	return { kind = "Network", message = message, cause = cause }
end

local function parseError(message: string, cause) -- 1 equivalent call inferred from this helper
	return { kind = "Parse", message = message, cause = cause }
end

local function schemaError(message: string, cause) -- 1 equivalent call inferred from this helper
	return { kind = "Schema", message = message, cause = cause }
end

local function engineError(message: string, cause) -- 1 equivalent call inferred from this helper
	return { kind = "Engine", message = message, cause = cause }
end

local function badRequestError(message: string, cause) -- 1 equivalent call inferred from this helper
	return { kind = "BadRequest", message = message, cause = cause }
end

local function rejectNetwork(message: string, cause)
	return Promise.reject(networkError(message, cause)) -- inferred equivalent call
end

local function rejectParse(message: string, cause)
	return Promise.reject(parseError(message, cause)) -- inferred equivalent call
end

local function rejectSchema(message: string, cause)
	return Promise.reject(schemaError(message, cause)) -- inferred equivalent call
end

local function rejectEngine(message: string, cause)
	return Promise.reject(engineError(message, cause)) -- inferred equivalent call
end

local function rejectBadRequest(message: string, cause)
	return Promise.reject(badRequestError(message, cause)) -- inferred equivalent call
end

return {
	networkError = networkError,
	parseError = parseError,
	schemaError = schemaError,
	engineError = engineError,
	badRequestError = badRequestError,
	rejectNetwork = rejectNetwork,
	rejectParse = rejectParse,
	rejectSchema = rejectSchema,
	rejectEngine = rejectEngine,
	rejectBadRequest = rejectBadRequest,
}