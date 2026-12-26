local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")

local AppLifecycleObserverService
pcall(function()
	AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")
end)

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local enableAudioPlaybackInApp = require(parent.MediaPlayback).enableAudioPlaybackInApp

local MomentsCommon = require(parent.MomentsCommon)
local Media = MomentsCommon.Media
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local ToMediaItem = require(parent.Moments.ToMediaItem)
local SharedFlags = require(parent.SharedFlags)
local FFlagProfileMomentSceneOutfitPoster = SharedFlags.FFlagProfileMomentSceneOutfitPoster

local useSignalState = SignalsReact.useSignalState

local function shouldPauseWhenAppHidden(): boolean -- 1 equivalent call inferred from this helper
	return UserInputService:GetDeviceType() ~= Enum.DeviceType.Desktop
end

local function defaultCreateCoordinator(p, masterVolume: number?)
	enableAudioPlaybackInApp()

	local profileMomentsAudioOutput = Instance.new("AudioDeviceOutput")
	profileMomentsAudioOutput.Name = "ProfileMomentsAudioOutput"
	profileMomentsAudioOutput.Parent = CoreGui

	local profileMomentsMediaHost = Instance.new("Folder")
	if profileMomentsMediaHost ~= nil then
		profileMomentsMediaHost.Name = "ProfileMomentsMediaHost"
		profileMomentsMediaHost.Parent = CoreGui
	end

	local v = {
		runService = RunService,
		contentProvider = ContentProvider,
	}

	local mediaPreloadCoordinator = Media.createMediaPreloadCoordinator(
		p,
		Media.selectPreloadPolicy(),
		Media.mediaTelemetry.noopSink,
		profileMomentsAudioOutput,
		v,
		{ parent = profileMomentsMediaHost, masterVolume = masterVolume }
	)

	local done = false

	return {
		provider = mediaPreloadCoordinator,
		dispose = function()
			if done then
				return
			end
			done = true
			mediaPreloadCoordinator.dispose()
			profileMomentsAudioOutput:Destroy()
			if profileMomentsMediaHost ~= nil then
				profileMomentsMediaHost:Destroy()
			end
		end,
	}
end

local function MomentsCarouselMediaProvider(props)
	local activeIndex = props.activeIndex
	local playbackActive = props.playbackActive
	local signalState = useSignalState(GetMomentsCapabilities(false).getIsAutoPlayEnabled)

	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(activeIndex)
		return { get = signal, set = set }
	end, {})

	local result2 = React.useMemo(function()
		local signal, set = Signals.createSignal(playbackActive)
		return { get = signal, set = set }
	end, {})

	local result3 = React.useMemo(function()
		local signal, set = Signals.createSignal(signalState)
		return { get = signal, set = set }
	end, {})

	local result4 = React.useMemo(function()
		local signal, set = Signals.createSignal(true)
		return { get = signal, set = set }
	end, {})

	React.useEffect(function()
		result.set(activeIndex)
	end, { activeIndex, result })

	React.useEffect(function()
		result2.set(playbackActive)
	end, { playbackActive, result2 })
	React.useEffect(function()
		result3.set(signalState)
	end, { signalState, result3 })

	React.useEffect(function()
		if not shouldPauseWhenAppHidden() or AppLifecycleObserverService == nil then -- inferred equivalent call
			return
		end
		local function onHidden()
			result4.set(false)
		end
		local function onShown()
			result4.set(true)
		end
		local connections = {
			AppLifecycleObserverService.OnHide:Connect(onHidden),
			AppLifecycleObserverService.OnUnhide:Connect(onShown),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { result4 })

	local mediaItems = React.useMemo(function()
		local mediaItems = {}
		for _, moment in props.moments do
			local mediaItem = ToMediaItem({ kind = "moment", moment = moment })
			if mediaItem ~= nil then
				mediaItem.cornerRadius = props.mediaCornerRadius

				if FFlagProfileMomentSceneOutfitPoster and moment.metadata.isMomentScene == true then
					mediaItem.captureType = Enum.CaptureType.Screenshot
					mediaItem.posterContent = nil
				end
				table.insert(mediaItems, mediaItem)
			end
		end
		return mediaItems
	end, { props.moments, props.mediaCornerRadius })

	local getPlaybackActive = React.useMemo(function()
		return function(p)
			return result2.get(p) and result4.get(p)
		end
	end, { result2, result4 })

	local result5 = React.useMemo(function()
		return {
			getActiveIndex = result.get,
			getItems = function(_)
				return mediaItems
			end,
			getPlaybackActive = getPlaybackActive,
			getCanAutoPlay = result3.get,
		}
	end, {
		mediaItems,
		result,
		getPlaybackActive,
		result3,
	})

	local createCoordinator = props.createCoordinator or defaultCreateCoordinator

	local coordinator = React.useMemo(function()
		return createCoordinator(result5, 0)
	end, { result5, createCoordinator, 0 })

	React.useEffect(function()
		return function()
			coordinator.dispose()
		end
	end, { coordinator })
	React.useImperativeHandle(props.handoffRef, function()
		return { release = coordinator.dispose }
	end, { coordinator })

	return React.createElement(
		Media.MediaPreloadProvider.Provider,
		{ controllerProvider = coordinator.provider },
		props.children
	)
end

return MomentsCarouselMediaProvider