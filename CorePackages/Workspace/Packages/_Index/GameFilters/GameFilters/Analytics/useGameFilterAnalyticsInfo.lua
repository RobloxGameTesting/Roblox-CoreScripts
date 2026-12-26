local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local React = require(parent.React)
local TopicInfosReducer = require(parent.TopicInfosRodux).TopicInfosReducer

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function useGameFilterAnalyticsInfo(key: string, sortPos: number)
	local result = useSelector(function(p)
		return p.Personalization[TopicInfosReducer.key][key]
	end)

	return React.useMemo(function()
		if result then
			return {
				gameSetTypeId = result.gameSetTypeId,
				gameSetTargetId = result.gameSetTargetId,
				sortPos = sortPos,
			}
		end
		return {}
	end, { result, sortPos })
end

return useGameFilterAnalyticsInfo