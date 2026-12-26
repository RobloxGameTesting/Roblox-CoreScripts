local HttpRbxApiService = game:GetService("HttpRbxApiService")
local ContentProvider = game:GetService("ContentProvider")

local APIUtil = {}

function APIUtil.getBaseDomain(): string
	local baseUrl = ContentProvider.BaseUrl
	if string.sub(baseUrl, #baseUrl) ~= "/" then
		baseUrl ..= "/"
	end
	local _, finish = string.find(baseUrl, "://")
	local _, finish2 = string.find(baseUrl, "%.", finish + 1)
	return string.sub(baseUrl, finish2 + 1)
end

local function requestAndRetry(callback, depth: number?)
	if depth == nil then
		depth = 0
	end

	local success, result = pcall(callback)

	if success then
		return true, result
	elseif depth >= 2 then
		return false, result
	end
	local v = 2 ^ (depth - 1)
	wait(v)
	return requestAndRetry(callback, depth + 1)
end

function APIUtil.requestAndRetryPost(a, b)
	return requestAndRetry(function()
		return HttpRbxApiService:PostAsyncFullUrl(a, b)
	end)
end

function APIUtil.requestAndRetryGet(p)
	return requestAndRetry(function()
		return HttpRbxApiService:GetAsyncFullUrl(p)
	end)
end

return APIUtil