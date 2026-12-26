local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)

local function noopCancel() end

local function normalizeResponse(responseBody)
	if typeof(responseBody) == "string" then
		return { statusCode = 200, responseBody = responseBody }
	end
	if typeof(responseBody) ~= "table" then
		return { statusCode = 200, responseBody = nil }
	end
	if responseBody.statusCode == nil then
		return { statusCode = 200, responseBody = HttpService:JSONEncode(responseBody) }
	end
	return responseBody
end

local function createMockNetwork(options)
	local options2 = options or {}
	local routes = options2.routes or {}

	local function request(p, callback)
		local respond
		for _, route in routes do
			if string.find(p.url, route.pattern, 1, true) then
				respond = route.respond
				break
			end
		end
		local callback2 = respond or options2.fallback

		if callback2 == nil then
			callback(true, {
				statusCode = 404,
				responseBody = HttpService:JSONEncode({
					message = "createMockNetwork: no route matched " .. p.url,
					code = 5,
				}),
			})
			return noopCancel
		end

		local success, result = pcall(callback2, p)
		if success then
			callback(true, normalizeResponse(result))
		else
			callback(false, tostring(result))
		end

		return noopCancel
	end

	return { request = request }
end

return createMockNetwork