local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local GetLuckyRecommendationStore = require(SquadsCore.Stores.GetLuckyRecommendationStore)

local function useLuckyRecommendationAnalytics(luckyRecommendationSessionId: string)
	local luckyRecommendationStore = GetLuckyRecommendationStore(false)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local localUserId = tonumber(useLocalUserId()) or 0

	local result = React.useMemo(
		function()
			return {
				fire = function(p: string, p2)
					local analyticsContext = luckyRecommendationStore.getAnalyticsContext()
					local v = {
						luckyRecommendationSessionId = luckyRecommendationSessionId,
						localUserId = localUserId,
						pickRequestId = analyticsContext.pickRequestId,
						revealType = analyticsContext.revealType,
						clientTimestamp = os.time(),
					}
					if p2 then
						v = Cryo.Dictionary.join(v, p2)
					end
					squadExternalContract.fireSquadAnalytics(p, v)
				end,
				getContext = function()
					return luckyRecommendationStore.getAnalyticsContext()
				end,
			}
		end,
		{
			luckyRecommendationSessionId,
			localUserId,
			luckyRecommendationStore.getAnalyticsContext,
			squadExternalContract.fireSquadAnalytics,
		}
	)

	return result
end

return useLuckyRecommendationAnalytics