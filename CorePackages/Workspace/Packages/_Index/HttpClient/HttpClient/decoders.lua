local HttpService = game:GetService("HttpService")

local parseApiError = require(script.Parent.parseApiError)
local parseLegacyError = require(script.Parent.parseLegacyError)
local types = require(script.Parent.types)
local isSuccess = require(script.Parent.httpStatus).isSuccess

local function bodyToString(responseBody) -- 3 equivalent calls inferred from this helper
	if responseBody == nil then
		return nil
	end
	if typeof(responseBody) == "buffer" then
		return buffer.tostring(responseBody)
	end
	return responseBody
end

local function tryJsonDecode(responseBody) -- 2 equivalent calls inferred from this helper
	local result = bodyToString(responseBody) -- inferred equivalent call
	if result == nil or result == "" then
		return nil
	end
	local success, result2 = pcall(HttpService.JSONDecode, HttpService, result)
	return if success then result2 else nil
end

local function decodeJson(callback)
	return function(p)
		local result = tryJsonDecode(p.responseBody) -- inferred equivalent call
		local apiError = parseApiError(result)
		if apiError then
			return nil, `api error {apiError.code}: {apiError.message}`, apiError.code
		end
		if not isSuccess(p.statusCode) then
			return nil, `http {p.statusCode}: {bodyToString(p.responseBody) or ""}`, p.statusCode -- inferred equivalent call
		end
		return callback(result), nil, nil
	end
end

local function decodeLegacyJson(callback)
	return function(p)
		local result = tryJsonDecode(p.responseBody) -- inferred equivalent call
		local legacyError = parseLegacyError(result)
		if legacyError then
			local err = legacyError.errors[1]
			return nil, `api error {err.code}: {err.message}`, err.code
		end
		if not isSuccess(p.statusCode) then
			return nil, `http {p.statusCode}: {bodyToString(p.responseBody) or ""}`, p.statusCode -- inferred equivalent call
		end
		return callback(result), nil, nil
	end
end

return {
	decodeJson = decodeJson,
	decodeLegacyJson = decodeLegacyJson,
}