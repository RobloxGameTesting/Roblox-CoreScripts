local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local function getCsrfToken(p)
	local headers = p.headers
	if headers == nil then
		return nil
	end
	for k, header in headers do
		if string.lower(tostring(k)) == "x-csrf-token" then
			return header
		end
	end
	return nil
end

local function mergeHeaders(headers, items) -- 1 equivalent call inferred from this helper
	local result = {}
	if headers then
		for k, header in headers do
			result[k] = header
		end
	end
	for k, item in items do
		result[k] = item
	end
	return result
end

local function withCsrfRetry(p)
	local function request(data, callback)
		local flag = false
		local fn

		fn = p.request(data, function(p2, p3)
			if flag then
				return
			end
			if not p2 or typeof(p3) ~= "table" then
				callback(p2, p3)
				return
			end

			if p3.statusCode ~= 403 then
				callback(true, p3)
				return
			end
			local csrfToken = getCsrfToken(p3)
			if csrfToken == nil then
				callback(true, p3)
				return
			end

			local v = {
				url = data.url,
				method = data.method,
				body = data.body,
				headers = mergeHeaders(data.headers, { ["x-csrf-token"] = csrfToken }), -- inferred equivalent call
			}
			fn = p.request(v, function(a, b)
				if flag then
					return
				end
				callback(a, b)
			end)
		end)

		return function()
			if flag then
				return
			end
			flag = true
			if fn then
				fn()
			end
		end
	end

	return { request = request }
end

return withCsrfRetry