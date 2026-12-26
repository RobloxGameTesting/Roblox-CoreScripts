local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local HttpService = game:GetService("HttpService")

local GamePassUrlBuilder = require(script.Parent.GamePassUrlBuilder)

local config = HttpRequest.config({
	requestFunction = function(p: string, p2: string, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
})

local function isUnreadableSuccess(p): boolean -- 1 equivalent call inferred from this helper
	if type(p) ~= "table" then
		return false
	end

	return p.HttpError == Enum.HttpError.OK and p.StatusCode == nil
end

local function requestRevokeGamePassOwnership(p: string)
	local revokeOwnershipUrl = GamePassUrlBuilder.buildRevokeOwnershipUrl(p)
	return config(revokeOwnershipUrl, "POST", { postBody = HttpService:JSONEncode({}) }):catch(function(err)
		if isUnreadableSuccess(err) then -- inferred equivalent call
			return nil
		end

		return Promise.reject(err)
	end)
end

return requestRevokeGamePassOwnership