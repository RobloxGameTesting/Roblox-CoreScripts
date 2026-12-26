local HttpService = game:GetService("HttpService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local UrlBuilder = require(parent.UrlBuilder)
local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local ExpChatShared = require(parent.ExpChatShared)
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local url = urlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts",
	query = {
		entryPoint = "InExperienceChatWindowOpen",
		promptStyle = "Modal",
	},
})()

local url2 = urlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts/impression",
})()

local shouldShowTooltip

local function reportImpression()
	local body = HttpService:JSONEncode({
		promptType = "GlobalChatTooltip",
		promptId = "GlobalChatTooltip",
	})

	local internal = HttpService:RequestInternal({
		Url = url2,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = body,
	})

	internal:Start(function(_, p)
		if p.StatusCode == 200 then
			result:debug("GlobalChatTooltip impression reported")
		else
			result:error(
				"GlobalChatTooltip impression failed: {} {}",
				tostring(p.StatusCode),
				p.StatusMessage or ""
			)
		end
	end)
end

local function fetchGlobalChatTooltipEligibility(callback, callback2)
	if shouldShowTooltip ~= nil then
		if callback then
			callback({ shouldShowTooltip = shouldShowTooltip })
		end
		return
	end

	local internal = HttpService:RequestInternal({
		Url = url,
		Method = "GET",
		Headers = { Accept = "application/json" },
	})

	internal:Start(function(_, data)
		if data.StatusCode == 200 then
			local success, result2 = pcall(function()
				return HttpService:JSONDecode(data.Body)
			end)

			if success and result2 then
				local customPrompts = result2.customPrompts
				local shouldShowTooltip2 = customPrompts ~= nil
					and type(customPrompts) == "table"
					and customPrompts.GlobalChatTooltip ~= nil

				shouldShowTooltip = shouldShowTooltip2

				if callback then
					callback({ shouldShowTooltip = shouldShowTooltip2 })
				end
			else
				shouldShowTooltip = false
				result:error("Failed to decode GlobalChatTooltip eligibility response")
				if callback2 then
					callback2()
				end
			end
		else
			shouldShowTooltip = false
			result:error(
				"GlobalChatTooltip eligibility request failed: {} {}",
				tostring(data.StatusCode),
				data.StatusMessage or ""
			)
			if callback2 then
				callback2()
			end
		end
	end)
end

return {
	fetchEligibility = fetchGlobalChatTooltipEligibility,
	reportImpression = reportImpression,
}