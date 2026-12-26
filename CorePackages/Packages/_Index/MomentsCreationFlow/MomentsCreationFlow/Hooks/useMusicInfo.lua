local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local AssetService = game:GetService("AssetService")

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local CreationFlowMusicInfoRetrieved = require(MomentsCreationFlow.Actions.CreationFlowMusicInfoRetrieved)

local useDispatch = MomentsCommon.Hooks.useDispatch
local useSelector = MomentsCommon.Hooks.useSelector

local Constants = require(MomentsCreationFlow.Constants)

return function(key: number?)
	local dispatch = useDispatch()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Music[key]
	end)

	React.useEffect(function()
		if not result and key then
			task.spawn(function()
				local entry = AssetService:GetAudioMetadataAsync({ key })[1]

				dispatch(CreationFlowMusicInfoRetrieved({ [key] = entry }))
			end)
		end
	end, { key, result, dispatch })

	return result
end