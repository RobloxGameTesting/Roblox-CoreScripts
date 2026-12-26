local AppStorageService = game:GetService("AppStorageService")

local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)

game:DefineFastInt("PlusReferralFlyoutBannerMaxImpressions", 10)

local function getImpressionCount(p: string): number -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return AppStorageService:GetItem(p)
	end)
	if success and typeof(result) == "string" and result ~= "" then
		return tonumber(result) or 0
	end
	return 0
end

local function incrementImpressionCount(p: string) -- 1 equivalent call inferred from this helper
	pcall(function()
		local v = getImpressionCount(p) + 1 -- inferred equivalent call
		AppStorageService:SetItem(p, tostring(v))
		AppStorageService:Flush()
	end)
end

local function usePlusReferralFlyoutBannerBlindness(flag: boolean, p: string, p2: number?): boolean
	local result = React.useState(function()
		return getImpressionCount(p) -- inferred equivalent call
	end)
	local v = p2 or game:GetFastInt("PlusReferralFlyoutBannerMaxImpressions")
	local flag2 = v == 0 or v > result
	local v2 = flag and flag2

	React.useEffect(function()
		if v2 then
			incrementImpressionCount(p) -- inferred equivalent call
		end
	end, { v2, p })

	return v2
end

return usePlusReferralFlyoutBannerBlindness