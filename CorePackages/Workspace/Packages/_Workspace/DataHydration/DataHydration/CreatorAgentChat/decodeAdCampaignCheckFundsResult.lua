local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local t = require(parent.t)

local store = require(script.Parent.Types.store)

local interface = t.interface({
	canFund = t.boolean,
	fundingSource = t.union(t.literal("ad_credit"), t.literal("robux"), t.literal("none")),
})

local function decodeAdCampaignCheckFundsResult(p)
	local success, result = interface(p)
	if not success then
		return nil, "Invalid ad campaign check funds response: " .. tostring(result)
	end

	return p, nil
end

return decodeAdCampaignCheckFundsResult