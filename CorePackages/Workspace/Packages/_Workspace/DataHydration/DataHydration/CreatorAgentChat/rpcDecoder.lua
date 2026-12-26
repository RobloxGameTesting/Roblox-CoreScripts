local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")
local HttpClient = require(parent.HttpClient)

local function tryJsonDecode(responseBody) -- 1 equivalent call inferred from this helper
	if responseBody == nil or responseBody == "" then
		return nil
	end
	local v = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else responseBody
	local success, result = pcall(HttpService.JSONDecode, HttpService, v)
	return if success then result else nil
end

local function rpcDecoder(callback)
	return function(p)
		local result = tryJsonDecode(p.responseBody) -- inferred equivalent call
		if typeof(result) == "table" and result.error then
			local err = result.error
			return nil, tostring(err.message or "JSON-RPC error"), err.code
		end
		if p.statusCode >= 200 and p.statusCode < 300 then
			local result2 = if typeof(result) == "table" then result.result else nil
			if callback ~= nil then
				local v, v2 = callback(result2)
				return v, v2, nil
			end
			return result2, nil, nil
		end
		local v
		if typeof(p.responseBody) == "buffer" then
			v = buffer.tostring(p.responseBody)
		else
			v = p.responseBody or ""
		end
		return nil, ("CAS HTTP %d: %s"):format(p.statusCode, v), nil
	end
end

return rpcDecoder