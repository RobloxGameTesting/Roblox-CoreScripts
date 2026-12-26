local HttpService = game:GetService("HttpService")
local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Url = require(parent.Http).Url

local Friends = DataHydration.Friends
local myHttpRequest = require(Friends.Networking.myHttpRequest)

return function(p, friendshipOriginSourceType: string?, p2)
	local fn = p2 or myHttpRequest
	local text = string.format("%s/users/%s/request-friendship", Url.FRIEND_URL, tostring(p))
	local postBody = HttpService:JSONEncode({
		friendshipOriginSourceType = friendshipOriginSourceType,
	})
	return fn(text, "POST", { postBody = postBody }):andThen(function()
		return nil
	end)
		:catch(function(err)
			local statusCode = if type(err) == "table" then err.StatusCode else nil
			local code
			local body = if type(err) == "table" then err.Body else nil
			if type(body) == "string" then
				local success, result = pcall(HttpService.JSONDecode, HttpService, body)
				if success and type(result) == "table" then
					local errors = result.errors
					if type(errors) == "table" and errors[1] then
						code = errors[1].code
					end
				end
			end
			error({ statusCode = statusCode, firstErrorCode = code })
		end)
end