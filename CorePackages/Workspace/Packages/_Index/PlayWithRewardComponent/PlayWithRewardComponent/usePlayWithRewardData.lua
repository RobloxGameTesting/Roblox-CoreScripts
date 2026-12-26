local AdService = game:GetService("AdService")
local ExperienceService = game:GetService("ExperienceService")

local PlayWithRewardComponent = script:FindFirstAncestor("PlayWithRewardComponent")
local FetchPlayWithRewardState = require(PlayWithRewardComponent.FetchPlayWithRewardState)
local shouldRenderPlayWithRewardBanner = require(PlayWithRewardComponent.shouldRenderPlayWithRewardBanner)

local parent = PlayWithRewardComponent.Parent
local PlayWithRewardState = require(parent.PlayWithRewardState)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)

local FFlagPlayWithRewardClearOnExperienceLeave = SharedFlags.FFlagPlayWithRewardClearOnExperienceLeave
local SetPlayWithRewardState = PlayWithRewardState.SetPlayWithRewardState
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local function usePlayWithRewardData(data)
	local universeId = data.universeId
	local shouldFetch = data.shouldFetch

	local playWithRewardData = useSelector(function(p)
		if p.PlayWithRewardState and p.PlayWithRewardState.universeId == universeId then
			return p.PlayWithRewardState
		end
		return nil
	end)
	local result = useSelector(function(p)
		return p.LocalUserId
	end)
	local dispatch = useDispatch()

	local ref
	if FFlagPlayWithRewardClearOnExperienceLeave then
		ref = React.useRef(false)
	end

	local onFetchDispatched = data.onFetchDispatched
	React.useEffect(function()
		if FFlagPlayWithRewardClearOnExperienceLeave then
			if not shouldFetch and not ref.current then
				return
			end
			if ref.current then
				ref.current = false
			end
		elseif not shouldFetch then
			return
		end

		local number = tonumber(result)
		if not number then
			return
		end
		if playWithRewardData and playWithRewardData.universeId == universeId then
			return
		end
		if onFetchDispatched then
			onFetchDispatched()
		end
		dispatch(FetchPlayWithRewardState(AdService, universeId, number)):catch(function() end)
	end, { shouldFetch, universeId, result, playWithRewardData, dispatch, onFetchDispatched })

	React.useEffect(function()
		local connection
		if FFlagPlayWithRewardClearOnExperienceLeave then
			connection = ExperienceService:RegisterForExperienceLeave(function()
				ref.current = true
				dispatch(SetPlayWithRewardState("", "", false, nil))
			end)
		end
		return function()
			dispatch(SetPlayWithRewardState("", "", false, nil))
			if connection then
				connection:Disconnect()
			end
		end
	end, { dispatch })

	local isAdDataExpected = false
	if playWithRewardData then
		local flowId = playWithRewardData.flowId
		local universeId2 = playWithRewardData.universeId
		local adData = playWithRewardData.adData
		isAdDataExpected = flowId ~= "" and playWithRewardData.isAdDataExpected
			or shouldRenderPlayWithRewardBanner(universeId, flowId, universeId2, adData)
	end

	return {
		playWithRewardData = playWithRewardData,
		showPlayWithReward = isAdDataExpected,
	}
end

return usePlayWithRewardData