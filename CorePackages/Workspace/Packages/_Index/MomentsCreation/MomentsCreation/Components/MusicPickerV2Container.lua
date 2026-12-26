local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local MusicPicker = require(parent.MusicPicker)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)

local useAudioPlayback = require(MomentsCreation.Hooks.useAudioPlayback)
local MusicEditor = require(MomentsCreation.Components.MusicEditor)
local GetMusicStore = require(MomentsCreation.Stores.GetMusicStore)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local Music = require(MomentsCreation.Types.Music)
local MomentsTypes = require(parent.MomentsTypes)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local FFlagMomentsCreationMusicPickerTabs = require(MomentsCreation.Flags.FFlagMomentsCreationMusicPickerTabs)
local FFlagMomentsAudioSaveButton = MomentsCommon.Flags.FFlagMomentsAudioSaveButton

local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets

local musicPicker = MusicPicker.MusicPicker
local MusicPickerContext = MusicPicker.MusicPickerContext

local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local function toItem(data) -- 1 equivalent call inferred from this helper
	return {
		id = data.AssetId,
		title = data.Title,
		artist = data.Artist,
		thumbnailAssetId = data.AssetId,
	}
end

local function mapStatus(state: string): string -- 1 equivalent call inferred from this helper
	if state == "loading" then
		return "loading"
	elseif state == "error" then
		return "error"
	end

	return "success"
end

local function useStoreContent()
	local musicStore = GetMusicStore()
	local creationFlowStrings = useCreationFlowStrings()

	local state, setState = useState(musicStore.getResults(false))
	local state2, setState2 = useState(musicStore.getSearchStatus(false))
	local isLoadingMore, setIsLoadingMore = useState(false)

	useEffect(function()
		return Signals.createEffect(function(p)
			setState(musicStore.getResults(p))
			setState2(musicStore.getSearchStatus(p))
			setIsLoadingMore(musicStore.getIsLoadingMore(p))
		end)
	end, {})

	return useMemo(function()
		local items = {}
		for k, data in state do
			items[k] = toItem(data) -- inferred equivalent call
		end
		return {
			items = items,
			status = mapStatus(state2), -- inferred equivalent call
			emptyText = creationFlowStrings.MusicNoResults,
			errorText = creationFlowStrings.MusicSearchError,
			retryText = creationFlowStrings.GeneralCtaRetry,

			onRetry = musicStore.retry,

			onLoadMore = musicStore.loadMore,
			isLoadingMore = isLoadingMore,
		}
	end, { state, state2, creationFlowStrings, musicStore, isLoadingMore })
end

local function useSavedContent() -- 1 equivalent call inferred from this helper
	local creationFlowStrings = useCreationFlowStrings()
	return useMemo(function()
		return {
			items = {},
			status = "success",
			emptyState = {
				title = creationFlowStrings.MusicSavedEmptyTitle,
				subtitle = creationFlowStrings.MusicSavedEmptySubtitle,
				icon = BuilderIcons.Icon.Bookmark,
			},
		}
	end, { creationFlowStrings })
end

local function MusicPickerV2Container(props)
	local controller = props.controller
	local playback = controller.preview.playback
	local creationFlowStrings = useCreationFlowStrings()
	local musicStore = GetMusicStore()
	local deviceInsets = useDeviceInsets()
	local storeContent = useStoreContent()
	local content = useSavedContent() -- inferred equivalent call
	local previewingId, setPreviewingId = useState(nil)
	local state, setState = useState(false)
	local savedIds, setSavedIds = useState({})

	local initialQuery, setInitialQuery = useState("")

	local state2, setState2 = useState(playback.getTimeLength(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setState2(playback.getTimeLength(p))
		end)
	end, { playback })

	local musicEdit, setMusicEdit = useState(nil)
	useEffect(function()
		return Signals.createEffect(function(p)
			local activeSession = controller.getActiveSession(p)
			setMusicEdit(if activeSession ~= nil then activeSession.getDraft(p) else nil)
		end)
	end, { controller })

	local audioPlayback = useAudioPlayback(previewingId ~= nil, previewingId, {
		autoplay = true,
		looping = false,
	})

	useEffect(function()
		playback.pause()
		musicStore.search("", state2)
	end, { state2 })

	useEffect(function()
		if not audioPlayback.playback.isPlaying then
			setPreviewingId(nil)
		end
	end, { audioPlayback.playback.isPlaying })

	local onClose = useCallback(function()
		playback.play()
		playback.setMuted(false)
		controller.discardActiveTool()
	end, { controller, playback })

	local onSelect = useCallback(function(p: number)
		local activeSession = controller.getActiveSession(false)
		if activeSession ~= nil then
			activeSession.update({ assetId = p, startTime = 0 })
		end
		setPreviewingId(nil)
		setState(true)

		local dict = { musicAssetId = tostring(p) }
		for k, v in makeCreationEventFields.makeToolFieldFromKind("music") do
			dict[k] = v
		end
		local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
		for k, creationBaseField in makeCreationEventFields.makeCreationBaseFields(sessionId) do
			dict[k] = creationBaseField
		end
		fireAnalyticsEvent(EventNames.EditingFlowMusicSelected, dict)
	end, { controller })

	local onBack = useCallback(function()
		local activeSession = controller.getActiveSession(false)
		if activeSession ~= nil then
			activeSession.update(nil)
		end
		setState(false)
		playback.pause()
	end, { controller, playback })

	local onDone = useCallback(function()
		setState(false)
		playback.play()
		playback.setMuted(false)
		controller.commitActiveTool()
	end, { controller, playback })

	local onStartTimeChanged = useCallback(function(startTime: number)
		local activeSession = controller.getActiveSession(false)
		local draft = if activeSession ~= nil then activeSession.getDraft(false) else nil
		if activeSession ~= nil and draft ~= nil then
			activeSession.update({ assetId = draft.assetId, startTime = startTime })
		end
	end, { controller })

	local togglePreview = useCallback(function(p: number)
		if previewingId == p then
			setPreviewingId(nil)
		else
			setPreviewingId(p)
			audioPlayback.playback.play()
		end
	end, { previewingId or 0 })

	local toggleSaved = useCallback(function(key: number)
		setSavedIds(function(items)
			local result = {}
			for k, item in items do
				if k ~= key then
					result[k] = item
				end
			end
			if not items[key] then
				result[key] = true
			end
			return result
		end)
	end, {})

	local onQueryChanged = useCallback(function(p: string)
		setPreviewingId(nil)
		setInitialQuery(p)
		musicStore.search(p, state2)
	end, { musicStore, state2 })

	local onTabChanged = useCallback(function(_: string)
		setPreviewingId(nil)
	end, {})

	local tabs = useMemo(function()
		local list = {
			{
				id = "trending",
				label = creationFlowStrings.MusicTabTrending,
				content = storeContent,
			},
		}

		if FFlagMomentsAudioSaveButton then
			table.insert(list, {
				id = "saved",
				label = "Saved",
				content = content,
			})
		end
		return list
	end, { creationFlowStrings, storeContent, content })

	local value = useMemo(function()
		return {
			previewingId = previewingId,
			togglePreview = togglePreview,
			savedIds = savedIds,
			toggleSaved = toggleSaved,
			showSaveButton = FFlagMomentsAudioSaveButton,
		}
	end, { previewingId or 0, savedIds, togglePreview, toggleSaved })

	if state and musicEdit ~= nil then
		return React.createElement(MusicEditor, {
			controller = controller,
			musicEdit = musicEdit,
			onBack = onBack,
			onDone = onDone,
			onStartTimeChanged = onStartTimeChanged,
		})
	end

	return React.createElement(MusicPickerContext.Provider, { value = value }, {
		Picker = React.createElement(musicPicker, {
			titleText = creationFlowStrings.EditingCtaMusic,
			searchPlaceholder = creationFlowStrings.GeneralSearchPlaceholder,

			showTabs = FFlagMomentsCreationMusicPickerTabs and FFlagMomentsAudioSaveButton,
			tabs = tabs,
			searchContent = storeContent,
			onQueryChanged = onQueryChanged,
			initialQuery = initialQuery,
			onTabChanged = onTabChanged,
			onSelect = onSelect,
			onClose = onClose,
			safeAreaInsets = { left = deviceInsets.left, right = deviceInsets.right },
			source = "moments",
		}),
	})
end

return MusicPickerV2Container