local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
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
local useSignalState = SignalsReact.useSignalState

local enableAudioPlaybackInApp = require(parent.MediaPlayback).enableAudioPlaybackInApp

local MomentsCommon = require(parent.MomentsCommon)
local Media = MomentsCommon.Media
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local createFeedMediaSource = require(script.Parent.createFeedMediaSource)
local getFeedMuteVariant = require(Moments.Components.FeedMuteToggle.getFeedMuteVariant)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)

local function shouldPauseWhenAppHidden(): boolean -- 1 equivalent call inferred from this helper
	local deviceType = UserInputService:GetDeviceType()
	return deviceType ~= Enum.DeviceType.Desktop
end

local function defaultCreateCoordinator(p)
	enableAudioPlaybackInApp()

	local momentMediaAudioOutput = Instance.new("AudioDeviceOutput")
	momentMediaAudioOutput.Name = "MomentMediaAudioOutput"
	momentMediaAudioOutput.Parent = CoreGui

	local folder = Instance.new("Folder")
	folder.Name = "MomentMediaRoot_" .. HttpService:GenerateGUID(false)
	folder.Parent = CoreGui

	local v = {
		runService = RunService,
		contentProvider = ContentProvider,
	}

	local mediaPreloadCoordinator = Media.createMediaPreloadCoordinator(
		p,
		Media.selectPreloadPolicy(),
		Media.mediaTelemetry.noopSink,
		momentMediaAudioOutput,
		v,
		{
			parent = folder,
			getUserMuted =
				if getFeedMuteVariant() ~= nil then GetMomentsPreferencesStore(false).getFeedGlobalMute else nil,
		}
	)

	return {
		provider = mediaPreloadCoordinator,
		dispose = function()
			mediaPreloadCoordinator.dispose()
			momentMediaAudioOutput:Destroy()
			folder:Destroy()
		end,
	}
end

local function MomentMediaCoordinatorProvider(props)
	local pager = props.pager
	local signalState = useSignalState(GetMomentsCapabilities(false).getIsAutoPlayEnabled)
	local playbackActive = props.playbackActive
	local createCoordinator = props.createCoordinator or defaultCreateCoordinator

	local result = React.useMemo(function()
		local signal, set = Signals.createSignal(playbackActive)
		return { get = signal, set = set }
	end, {})

	local result2 = React.useMemo(function()
		local signal, set = Signals.createSignal(signalState)
		return { get = signal, set = set }
	end, {})
	local result3 = React.useMemo(function()
		local signal, set = Signals.createSignal(true)
		return { get = signal, set = set }
	end, {})

	React.useEffect(function()
		result.set(playbackActive)
	end, { playbackActive, result })
	React.useEffect(function()
		result2.set(signalState)
	end, { signalState, result2 })

	React.useEffect(function()
		if not shouldPauseWhenAppHidden() then -- inferred equivalent call
			return
		end
		local function onHidden()
			result3.set(false)
		end
		local function onShown()
			result3.set(true)
		end
		local connections = {}
		if AppLifecycleObserverService ~= nil then
			table.insert(connections, AppLifecycleObserverService.OnHide:Connect(onHidden))
			table.insert(connections, AppLifecycleObserverService.OnUnhide:Connect(onShown))
		end
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { result3 })

	local result4 = React.useMemo(function()
		return function(p)
			return result.get(p) and result3.get(p)
		end
	end, { result, result3 })

	local coordinator = React.useMemo(function()
		local feedMediaSource = createFeedMediaSource(pager, result4, result2.get)
		return createCoordinator(feedMediaSource)
	end, {
		pager,
		createCoordinator,
		result4,
		result2,
	})

	React.useEffect(function()
		return function()
			coordinator.dispose()
		end
	end, { coordinator })

	React.useEffect(function()
		local onMediaItemLoadAttempted = props.onMediaItemLoadAttempted
		local onMediaItemFailed = props.onMediaItemFailed
		if onMediaItemLoadAttempted == nil and onMediaItemFailed == nil then
			return
		end

		local set = {}
		local set2 = {}
		local flag = false
		local effect = Signals.createEffect(function(p)
			local controllerMap = coordinator.provider.getControllerMap(p)
			for k, controller in controllerMap do
				if onMediaItemLoadAttempted ~= nil and not set[k] then
					set[k] = true

					task.defer(function()
						if not flag then
							onMediaItemLoadAttempted(k)
						end
					end)
				end
				local state = if onMediaItemFailed ~= nil then controller.getState(p) else nil
				if state ~= nil and state.readiness == "Failed" and not set2[k] then
					set2[k] = true

					local failureReason = state.failureReason
					task.defer(function()
						if not flag then
							onMediaItemFailed(k, failureReason)
						end
					end)
				end
			end
		end)

		return function()
			flag = true
			effect()
		end
	end, { coordinator, props.onMediaItemLoadAttempted, props.onMediaItemFailed })

	return React.createElement(
		Media.MediaPreloadProvider.Provider,
		{ controllerProvider = coordinator.provider },
		props.children
	)
end

return MomentMediaCoordinatorProvider