local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local Promise = require(parent.Promise)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local function PostDismissIntervention(intervention_id: string)
	local dismissIntervention = UrlBuilder.usermoderation.dismissIntervention()
	local json = HttpService:JSONEncode({ intervention_id = intervention_id })

	return Promise.new(function(resolve, reject)
		task.defer(function()
			local success, result = pcall(function()
				return HttpRbxApiService:PostAsyncFullUrl(dismissIntervention, json, Enum.ThrottlingPriority.Default)
			end)

			if success then
				local success2, result2 = pcall(function()
					return HttpService:JSONDecode(result)
				end)

				if success2 then
					resolve(result2)
				else
					reject({ error = "Failed to parse JSON response", details = result2 })
				end
			else
				reject({ error = "HTTP request failed", details = result })
			end
		end)
	end)
end

return PostDismissIntervention