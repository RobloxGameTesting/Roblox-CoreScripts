local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)

local function encodeJson(value): (string, string)
	return HttpService:JSONEncode(value), "application/json"
end

local function encodeRaw(p: string)
	return function(value)
		local typeName = typeof(value)
		if typeName ~= "string" and typeName ~= "buffer" then
			error(`encodeRaw: expected string or buffer body, got {typeName}`)
		end
		return value, p
	end
end

return {
	encodeJson = encodeJson,
	encodeRaw = encodeRaw,
}