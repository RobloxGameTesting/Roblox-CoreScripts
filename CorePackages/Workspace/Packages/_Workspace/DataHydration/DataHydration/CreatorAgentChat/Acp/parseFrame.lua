local HttpService = game:GetService("HttpService")

local types = require(script.Parent.Parent.types)

local function trim(text: string): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function stripFrame(text: string)
	local kind = trim(text) -- inferred equivalent call
	if kind == "" then
		return nil
	end
	if kind:sub(1, 1) == ":" then
		return nil
	end
	if kind:sub(1, 5) == "data:" then
		kind = trim(kind:sub(6)) -- inferred equivalent call
		if kind == "" or kind == "[DONE]" then
			return nil
		end
	end
	return kind
end

local function parseFrame(text: string)
	local stripFrame2 = stripFrame(text)
	if stripFrame2 == nil then
		return nil
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, stripFrame2)
	if not success or typeof(result) ~= "table" then
		return nil
	end

	if result.jsonrpc == nil then
		return nil
	end

	local flag = typeof(result.method) == "string" and result.method ~= ""
	local hasId = result.id ~= nil
	local isTable = typeof(result.error) == "table"

	if flag and not hasId then
		local params = result.params
		if params ~= nil and typeof(params) ~= "table" then
			return nil
		end
		local params2 = params or {}

		return {
			kind = "notification",
			notification = {
				method = result.method,
				params = params2,
			},
		}
	end

	if hasId and isTable and not flag then
		return {
			kind = "response",
			response = {
				jsonrpc = result.jsonrpc,
				id = result.id,
				result = nil,
				error = result.error,
			},
		}
	end

	return nil
end

return parseFrame