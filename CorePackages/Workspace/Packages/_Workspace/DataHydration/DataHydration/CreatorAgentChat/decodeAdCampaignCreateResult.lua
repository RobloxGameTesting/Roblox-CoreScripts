local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local t = require(parent.t)

local store = require(script.Parent.Types.store)
local FFlagBuildAgentAdCampaignCard = require(script.Parent.FFlagBuildAgentAdCampaignCard)

local interface = t.interface({
	campaignId = t.string,
	status = t.string,
	toolCallId = t.optional(t.string),
})

local function decodeAdCampaignCreateResult(data)
	local success, result = interface(data)
	if not success then
		return nil, "Invalid ad campaign create response: " .. tostring(result)
	end

	if data.campaignId == "" then
		return nil, "Invalid ad campaign create response: campaignId must be non-empty"
	end
	if FFlagBuildAgentAdCampaignCard and (data.status == "" or data.toolCallId == "") then
		return nil, "Invalid ad campaign create response: status and toolCallId must be non-empty"
	end

	return data, nil
end

return decodeAdCampaignCreateResult