local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local AvatarMomentView = require(script.Parent.AvatarMomentView)
local Constants = require(MomentsCreation.Constants)
local useCreationMusicSync = require(MomentsCreation.Hooks.useCreationMusicSync)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function disposeMomentScene(p) -- 3 equivalent calls inferred from this helper
	pcall(function()
		p.root.Parent = nil
	end)
	pcall(p.dispose)
end

local function useAvatarMomentViewModel(data)
	local preview = data.preview
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(0)

	local creationMusicSync = useCreationMusicSync(preview, Constants.ScreenshotMusicDuration, data.ttsAudio)
	local music = creationMusicSync.music
	local elapsed = creationMusicSync.audio.timeline.elapsed

	React.useEffect(function()
		preview.bindEngine(nil)
		preview.setDuration(Constants.ScreenshotMusicDuration)
		preview.setTimeLength(Constants.ScreenshotMusicDuration)
		preview.setPosition(0)
		preview.setReadiness("Loading")

		ref4.current += 1
		local current = ref4.current
		task.spawn(function()
			local success, result = pcall(function()
				return require(parent.MomentScenes).createMomentScene(data.avatarMoment.SceneSpec)
			end)
			if current ~= ref4.current then
				if success and result ~= nil then
					disposeMomentScene(result) -- inferred equivalent call
				end
				return
			end
			if not success or result == nil then
				warn(`Failed to build Avatar Moment scene: {result}`)
				preview.setReadiness("Failed")
				return
			end

			local refCurrent = ref.current
			local current2 = ref2.current
			if refCurrent == nil or current2 == nil then
				disposeMomentScene(result) -- inferred equivalent call
				return
			end

			ref3.current = result
			result.root.Parent = current2
			refCurrent.CurrentCamera = result.camera
			result.playhead.play()
			preview.setReadiness("Ready")
		end)

		return function()
			ref4.current += 1
			local current = ref3.current
			ref3.current = nil
			if current ~= nil then
				disposeMomentScene(current) -- inferred equivalent call
			end
		end
	end, { preview, data.avatarMoment })

	React.useEffect(function()
		preview.setPosition(if music ~= nil then math.clamp(elapsed, 0, Constants.ScreenshotMusicDuration) else 0)
	end, { preview, music, elapsed })

	local worldModelRef = React.useCallback(function(current)
		if current == nil and ref3.current ~= nil then
			pcall(function()
				ref3.current.root.Parent = nil
			end)
		end
		ref2.current = current
	end, {})

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if data.onAbsoluteSizeChanged ~= nil then
			data.onAbsoluteSizeChanged(guiObject)
		end
		if data.onResolutionChanged ~= nil then
			data.onResolutionChanged(guiObject.AbsoluteSize)
		end
	end, { data.onAbsoluteSizeChanged, data.onResolutionChanged })

	return {
		viewportFrameRef = ref,
		worldModelRef = worldModelRef,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		children = data.children,
	}
end

return useAvatarMomentViewModel