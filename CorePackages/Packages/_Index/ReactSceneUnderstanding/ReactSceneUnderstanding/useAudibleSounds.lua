local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local React = require(ReactSceneUnderstanding.Parent.React)
local ReactUtils = require(ReactSceneUnderstanding.Parent.ReactUtils)
local SceneAnalysisContext = require(ReactSceneUnderstanding.SceneAnalysisContext)
local enums = require(ReactSceneUnderstanding.enums)
local useCameraState = require(ReactSceneUnderstanding.useCameraState)
local sortByAudibleVolume = require(ReactSceneUnderstanding.audio.sortByAudibleVolume)
local useAudioSources = require(ReactSceneUnderstanding.audio.useAudioSources)
local useTimedLoop = require(ReactSceneUnderstanding.useTimedLoop)

local useCallback = React.useCallback
local useEffect = React.useEffect
local usePrevious = ReactUtils.usePrevious

local function useAudibleSounds()
	local result = SceneAnalysisContext.use()
	local audioSources = useAudioSources()
	local cameraState = useCameraState()
	local previous = usePrevious(cameraState)

	local callback = useCallback(function()
		result.setAudibleSounds(sortByAudibleVolume(audioSources))
	end, { audioSources, result.setAudibleSounds })

	useTimedLoop(1, function()
		callback()
	end)

	useEffect(function()
		if #result.audibleSounds == 0 and #audioSources > 0 then
			callback()
		end
	end, { #result.audibleSounds, #audioSources, callback })

	useEffect(function()
		if cameraState ~= previous and cameraState == enums.CameraState.Idle then
			callback()
		end
	end, { cameraState, previous, callback })

	return result.audibleSounds
end

return useAudibleSounds