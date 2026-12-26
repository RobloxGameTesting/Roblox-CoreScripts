local HttpService = game:GetService("HttpService")

local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local FFlagMomentsAvatarLookPublishErrors = require(parent.SharedFlags).FFlagMomentsAvatarLookPublishErrors

local url = Http.Url.APIS_URL .. "look-api/v1/avatar-moments/create"

local function bodyToString(responseBody) -- 1 equivalent call inferred from this helper
	if typeof(responseBody) == "string" then
		return responseBody
	elseif typeof(responseBody) == "buffer" then
		return buffer.tostring(responseBody)
	end
	return ""
end

local function createAvatarMomentLook(body, p)
	local request = HttpClient.createRequest({
		networkImpl = if p and p.network then p.network else HttpClient.createRequestInternalNetwork(),
		method = "POST",
		url = url,
		headers = { ["Content-Type"] = "application/json" },
		body = body,
		analyticsKey = "moments-creation.create-avatar-moment-look",
		decode = function(p)
			local result = bodyToString(p.responseBody) -- inferred equivalent call
			local outfitId
			local errorCode
			local success, result2 = pcall(HttpService.JSONDecode, HttpService, result)
			if success and type(result2) == "table" then
				if type(result2.outfitId) == "number" then
					outfitId = result2.outfitId
				end
				if FFlagMomentsAvatarLookPublishErrors and type(result2.errorCode) == "number" then
					errorCode = result2.errorCode
				end
			end
			return {
				statusCode = p.statusCode,
				outfitId = outfitId,
				errorCode = errorCode,
			}
		end,
	})
	return HttpClient.asPromise(request)
end

return createAvatarMomentLook