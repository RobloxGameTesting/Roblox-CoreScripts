local UniversalFeatureRestrictions = script:FindFirstAncestor("UniversalFeatureRestrictions")
local parent = UniversalFeatureRestrictions.Parent

local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Promise = require(parent.Promise)
local buildQueryString = require(UniversalFeatureRestrictions.Utils.buildQueryString)

local function GetModerationDetail(p)
	local moderationDetail = UrlBuilder.usermoderation.moderationDetail()
	local text = moderationDetail .. buildQueryString(p)

	return Promise.new(function(resolve, reject)
		task.defer(function()
			local success, result = pcall(function()
				return HttpRbxApiService:GetAsyncFullUrl(text, Enum.ThrottlingPriority.Default)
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

return GetModerationDetail