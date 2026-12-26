local HttpService = game:GetService("HttpService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local UrlBuilder = require(parent.UrlBuilder)
local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local ExpChatShared = require(parent.ExpChatShared)
local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local FFlagExpChatUseUnifiedTooltipStore = ExpChatShared.Flags.FFlagExpChatUseUnifiedTooltipStore
local defineFastFlag = game:DefineFastFlag("ExpChatUseTooltipPromptStyle", false)

local url = urlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts",
	query = {
		entryPoint = "InExperienceChatWindowOpen",
		promptStyle = defineFastFlag and "Tooltip" or "Modal",
	},
})()

local url2 = urlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts/impression",
})()

local customPrompts

local function reportImpression(p: string)
	if not FFlagExpChatUseUnifiedTooltipStore then
		return
	end

	local body = HttpService:JSONEncode({
		promptType = p,
		promptId = p,
	})

	local internal = HttpService:RequestInternal({
		Url = url2,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = body,
	})

	internal:Start(function(_, p2)
		if p2.StatusCode == 200 then
			result:debug("ChatTooltip impression reported: {}", p)
		else
			result:error(
				"ChatTooltip impression failed for {}: {} {}",
				p,
				tostring(p2.StatusCode),
				p2.StatusMessage or ""
			)
		end
	end)
end

local function fetchAllTooltipEligibility(callback, callback2)
	if not FFlagExpChatUseUnifiedTooltipStore then
		return
	end

	if customPrompts ~= nil then
		if callback then
			callback({ customPrompts = customPrompts })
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
				local customPrompts2 = result2.customPrompts
				if type(customPrompts2) ~= "table" then
					customPrompts2 = {}
				end

				customPrompts = customPrompts2

				if callback then
					callback({ customPrompts = customPrompts2 })
				end
			else
				customPrompts = {}
				result:error("Failed to decode ChatTooltip eligibility response")
				if callback2 then
					callback2()
				end
			end
		else
			customPrompts = {}
			result:error(
				"ChatTooltip eligibility request failed: {} {}",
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
	fetchAllTooltipEligibility = fetchAllTooltipEligibility,
	reportImpression = reportImpression,
}