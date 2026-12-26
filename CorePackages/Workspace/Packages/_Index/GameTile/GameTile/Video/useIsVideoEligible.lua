local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local FetchGamePlayabilityAndProductInfo = require(parent.GameDetailRodux).FetchGamePlayabilityAndProductInfo
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus

local isVideoEligibleForPlayability = require(parent.VideoUtils).isVideoEligibleForPlayability

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function useIsVideoEligible(key, flag: boolean?)
	local done = useSelector(function(p)
		return FetchGamePlayabilityAndProductInfo.GetFetchingStatus(p, key)
	end)

	local result = useSelector(function(p)
		return p.PlayabilityStatus and p.PlayabilityStatus[key] or nil
	end)

	return isVideoEligibleForPlayability(
		done == retrievalStatus.Done,
		result,
		flag
	)
end

return useIsVideoEligible