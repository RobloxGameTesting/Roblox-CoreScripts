local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local dependencyArray = RoactUtils.Hooks.dependencyArray

local AnalyticsConstants = require(script.Parent.AnalyticsConstants)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction
local useGameJoinCardAnalytics = require(script.Parent.useGameJoinCardAnalytics)

local function useAgeCheckCompletionLogger(kind: string)
	local universeId = if kind ~= "" then kind else nil
	return React.useCallback(function(outcome)
		useGameJoinCardAnalytics.logJoinCardAgeCheckVerificationOutcome({
			universeId = universeId,
			outcome = outcome,
		})
	end, { universeId })
end

local function useAgeCheckPressLogger(data)
	local userId = data.userId
	local absolutePosition = data.absolutePosition
	local joinGameCardId = data.joinGameCardId
	local joinAgeCheckUpsellFlow = data.joinAgeCheckUpsellFlow
	local universeId = if data.universeId ~= "" then data.universeId else nil

	return React.useCallback(function()
		useGameJoinCardAnalytics.logGameJoinCardButtonEvent(GameJoinCardButtonAction.AgeCheckUnlock, {
			friendId = userId,
			universeId = universeId,
			absolutePosition = absolutePosition,
			joinGameCardId = joinGameCardId,
		})
		joinAgeCheckUpsellFlow()
	end, dependencyArray(userId, universeId, absolutePosition, joinGameCardId, joinAgeCheckUpsellFlow))
end

return {
	useAgeCheckCompletionLogger = useAgeCheckCompletionLogger,
	useAgeCheckPressLogger = useAgeCheckPressLogger,
}