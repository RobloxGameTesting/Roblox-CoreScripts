local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetPlaytestLoadingStore = require(parent.BuildExperiencePlaytestLaunch.GetPlaytestLoadingStore)

local function getIsPlaytestLoadingForPlaceId(p, playtestPlaceId: number?)
	local playtestLoadingStore = GetPlaytestLoadingStore(p)
	if playtestPlaceId == nil then
		return false
	end
	return playtestLoadingStore.getIsPlaytestLoadingForPlaceId(playtestPlaceId)(p)
end

local function useChatPlaytestFooter(p, p2: string)
	local launchPlaytest = p.launchPlaytest
	local callback = React.useCallback(function(p3)
		return getIsPlaytestLoadingForPlaceId(p3, p.playtestPlaceId)
	end, { p.playtestPlaceId })
	local isPlaytestLoading = SignalsReact.useSignalState(callback)

	local callback2 = React.useCallback(function()
		if not launchPlaytest or isPlaytestLoading then
			return
		end

		launchPlaytest(p2)
	end, { isPlaytestLoading, launchPlaytest, p2 })

	return {
		onPlaytest = if p.playtestPlaceId ~= nil and launchPlaytest then callback2 else nil,
		isPlaytestLoading = isPlaytestLoading,
	}
end

return useChatPlaytestFooter