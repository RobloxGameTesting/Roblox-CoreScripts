local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local HttpService = game:GetService("HttpService")

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)
local audioDuckingFastInts = require(MomentsCommon.Media.audioDuckingFastInts)
local FFlagMomentsVideoPermissionContextFix = require(MomentsCommon.Flags.FFlagMomentsVideoPermissionContextFix)

local function toAssetUri(assetId, assetAccessContext: string?, flag: boolean?)
	if typeof(assetId) == "string" and string.find(assetId, "://") ~= nil then
		return assetId
	end
	local text = `rbxassetid://{assetId}`
	if assetAccessContext ~= nil and assetAccessContext ~= "" then
		local text2 = `{text}&accessContext={HttpService:UrlEncode(assetAccessContext)}`
		return if flag then text2 else `{text2}&permissionContext=ignoreUniverse`
	end
	return text
end

local function hasAudioRemaining(timePosition: number, timeLength: number): boolean -- 2 equivalent calls inferred from this helper
	return timeLength <= 0 or timeLength > timePosition
end

local function defaultLoadSpeech(object)
	if not game:GetEngineFeature("TextToSpeechPlatformPreview") then
		return Enum.AssetFetchStatus.Failure
	end
	return object:LoadPlatformAsync()
end

local function createTtsNode(data, p)
	local parent = data.parent
	assert(parent ~= nil, "createTtsNode: spec.parent (the item media folder) is required")

	local assetId = data.assetId
	local assetAccessContext = data.assetAccessContext
	local startTime = data.startTime or 0
	local region = {
		startTime = startTime,
		endTime = nil,
	}

	local volume = data.volume or audioDuckingFastInts.getTtsVolume()

	local content = if assetId ~= nil then Content.fromUri(toAssetUri(assetId, assetAccessContext)) else nil

	local content2 = content

	if FFlagMomentsVideoPermissionContextFix and game.GameId == 0 and assetId ~= nil then
		content2 = Content.fromUri(toAssetUri(assetId, assetAccessContext, true))
	end
	local audioSource
	if content2 ~= nil then
		local audioPlayer = Instance.new("AudioPlayer")
		audioPlayer.Name = `Tts_{data.id}`
		audioPlayer.AudioContent = content2

		audioPlayer.PlaybackSpeed = 0
		audioPlayer.TimePosition = 0
		audioPlayer.Parent = parent
		audioSource = audioPlayer
	end

	local text = data.text
	local v
	if audioSource == nil and text ~= nil and text ~= "" then
		local audioTextToSpeech = Instance.new("AudioTextToSpeech")
		audioTextToSpeech.Name = `Tts_{data.id}`
		audioTextToSpeech.Text = text
		audioTextToSpeech.VoiceId = tostring(data.voiceId)
		audioTextToSpeech.PlaybackSpeed = 0
		audioTextToSpeech.TimePosition = 0
		audioTextToSpeech.Parent = parent
		v = audioTextToSpeech

		audioSource = audioTextToSpeech
	end
	local loadSpeech = p.loadSpeech or defaultLoadSpeech

	local flag = v == nil
	local flag2 = false

	local flag3 = false

	local function assets()
		return if content ~= nil then { content } else {}
	end

	local function download()
		if flag3 then
			return
		end
		if v ~= nil and not flag2 then
			flag2 = true

			task.spawn(function()
				local success, result = pcall(loadSpeech, v)

				if flag3 or not success or result ~= Enum.AssetFetchStatus.Success then
					return
				end
				flag = true
			end)
		end
		if content == nil then
			return
		end

		p.contentProvider:PreloadAsync({ content.Uri })
	end

	local flag4 = false
	local flag5 = false

	local currentSeconds

	local function play()
		if flag3 or audioSource == nil then
			return
		end

		flag4 = true
	end

	local function pause()
		if flag3 or audioSource == nil then
			return
		end
		flag4 = false
		flag5 = false
		audioSource.PlaybackSpeed = 0
	end

	local function seek(x: number)
		if flag3 or audioSource == nil then
			return
		end
		local timePosition = math.max(0, x - startTime)
		local timeLength = audioSource.TimeLength
		if timeLength > 0 then
			timePosition = math.clamp(timePosition, 0, timeLength)
		end
		audioSource.TimePosition = timePosition
	end

	local function realignToRegionStart()
		if flag3 or audioSource == nil then
			return
		end
		audioSource.PlaybackSpeed = 0
		audioSource.TimePosition = 0
		flag5 = false
	end

	local function syncToClock(seconds: number)
		if flag3 or audioSource == nil or not flag4 or not flag then
			return
		end

		local previousSeconds = currentSeconds
		currentSeconds = seconds
		local flag6 = previousSeconds ~= nil and previousSeconds < seconds

		if seconds >= startTime then
			local timePosition = math.max(0, seconds - startTime)
			if not flag5 then
				if not flag6 then
					return
				end

				if not hasAudioRemaining(timePosition, audioSource.TimeLength) then -- inferred equivalent call
					return
				end
				audioSource.TimePosition = timePosition
				audioSource.PlaybackSpeed = 1
				if not audioSource.IsPlaying then
					audioSource:Play()
				end
				flag5 = true
			elseif hasAudioRemaining(timePosition, audioSource.TimeLength) then -- inferred equivalent call
				local offset = timePosition - audioSource.TimePosition
				if offset > 0.1 or offset < -0.5 then
					audioSource.TimePosition = timePosition
				end
			end
		elseif flag5 then
			audioSource.PlaybackSpeed = 0
			audioSource.TimePosition = 0
			flag5 = false
		end
	end

	local function getRegion()
		return region
	end

	local function dispose()
		if flag3 then
			return
		end
		flag3 = true
		if audioSource ~= nil then
			audioSource:Destroy()
		end
	end

	local ttsNode = {
		id = data.id,
		kind = "tts",
		assets = assets,
		download = download,
		usesDecoder = false,
		play = play,
		pause = pause,
		seek = seek,
		realignToRegionStart = realignToRegionStart,
		syncToClock = syncToClock,
		getRegion = getRegion,
		dispose = dispose,
	}

	if audioSource ~= nil then
		function ttsNode.getAudioSource()
			return audioSource
		end
		ttsNode.audioStem = {
			stemId = data.id,
			defaultVolume = volume,
			role = "sidechain",
		}
	end

	return ttsNode
end

return {
	kind = "tts",
	create = createTtsNode,
	hasAudioRemaining = hasAudioRemaining,
}