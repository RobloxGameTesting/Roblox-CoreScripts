local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local t = require(parent.t)

local store = require(script.Parent.Types.store)

local interface = t.interface({
	status = t.union(t.literal("none"), t.literal("processing"), t.literal("created"), t.literal("failed")),
	campaignId = t.optional(t.string),
})

local function decodeAdCampaignToolCallStatusResult(p)
	local success, result = interface(p)
	if not success then
		return nil, "Invalid ad campaign tool-call status response: " .. tostring(result)
	end
	if p.status == "" or p.campaignId == "" then
		return nil, "Invalid ad campaign tool-call status response: status and campaignId must be non-empty"
	end
	return p, nil
end

return decodeAdCampaignToolCallStatusResult