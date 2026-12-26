local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local HttpService = game:GetService("HttpService")
local Promise = require(parent.Promise)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local url = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts",
	query = { entryPoint = "SelfUserProfileOpen" },
})()
local function fetchFramesPromptId()
	return Promise.new(function(resolve, reject)
		local internal = HttpService:RequestInternal({
			Url = url,
			Method = "GET",
		})
		internal:Start(function(flag, p)
			if not flag or not p or p.StatusCode ~= 200 then
				reject()
				return
			end
			local json = p.Body
			if typeof(json) == "string" then
				local success, result = pcall(function()
					return HttpService:JSONDecode(json)
				end)
				if not success then
					reject()
					return
				end
				json = result
			end
			local pageEntries = json and (json.pageEntries or json.page_entries)
			if not pageEntries then
				reject()
				return
			end
			for _, pageEntry in pageEntries do
				local pageEntry2 = pageEntry.pageEntry or pageEntry.page_entry
				local robloxComponent = pageEntry2 and (pageEntry2.robloxComponent or pageEntry2.roblox_component)
				if robloxComponent == "ProfileCompletionCardCarousel" then
					local identifier = pageEntry2.identifier
					if identifier and identifier ~= "" then
						resolve(identifier)
						return
					end
				end
			end
			reject()
		end)
	end)
end

return fetchFramesPromptId