local AppStorageService = game:GetService("AppStorageService")

local parent = script:FindFirstAncestor("FlyoutSidePanel").Parent
local React = require(parent.React)

local function getImpressionCount(p: string): number -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return AppStorageService:GetItem(p)
	end)
	if success and typeof(result) == "string" and result ~= "" then
		return tonumber(result) or 0
	end
	return 0
end

local function markSeen(p: string) -- 1 equivalent call inferred from this helper
	pcall(function()
		AppStorageService:SetItem(p, "1")
		AppStorageService:Flush()
	end)
end

local function usePlusReferralFlyoutNewBadge(callback, p: string)
	local shouldShowNewBadge = React.useState(function()
		return getImpressionCount(p) < 1 -- inferred equivalent call
	end)

	local onActivated = React.useCallback(function()
		if shouldShowNewBadge then
			markSeen(p) -- inferred equivalent call
		end
		callback()
	end, { shouldShowNewBadge, callback, p })

	return {
		shouldShowNewBadge = shouldShowNewBadge,
		onActivated = onActivated,
	}
end

return usePlusReferralFlyoutNewBadge