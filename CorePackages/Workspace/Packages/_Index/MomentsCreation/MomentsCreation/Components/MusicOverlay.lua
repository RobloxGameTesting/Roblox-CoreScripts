local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)

local Button = Foundation.Button
local Icon = Foundation.Icon
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local TextInput = Foundation.TextInput
local View = Foundation.View

local MagnifyingGlass = BuilderIcons.Icon.MagnifyingGlass

local useAudioPlayback = require(MomentsCreation.Hooks.useAudioPlayback)
local MusicEditor = require(MomentsCreation.Components.MusicEditor)
local MusicPreviewItem = require(MomentsCreation.Components.MusicPreviewItem)
local GetMusicStore = require(MomentsCreation.Stores.GetMusicStore)

local GetFFlagMomentsCreationMusicSearchStateFix = require(MomentsCreation.Flags.GetFFlagMomentsCreationMusicSearchStateFix)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)

local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames

local useCallback = React.useCallback
local useEffect = React.useEffect

local useState = React.useState
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local function MusicOverlay(props)
	local controller = props.controller
	local playback = controller.preview.playback

	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlowStrings = useCreationFlowStrings()
	local musicStore = GetMusicStore()

	local text, setText = useState("")
	local state, setState = useState(nil)
	local state2, setState2 = useState(false)

	local state3, setState3 = useState(playback.getTimeLength(false))
	local state4, setState4 = useState(musicStore.getResults(false))
	local state5, setState5 = useState(musicStore.getSearchStatus(false))

	useEffect(function()
		return Signals.createEffect(function(p)
			setState3(playback.getTimeLength(p))
			setState4(musicStore.getResults(p))
			setState5(musicStore.getSearchStatus(p))
		end)
	end, { playback, musicStore })

	local musicEdit, setMusicEdit = useState(nil)
	useEffect(function()
		return Signals.createEffect(function(p)
			local activeSession = controller.getActiveSession(p)
			setMusicEdit(if activeSession ~= nil then activeSession.getDraft(p) else nil)
		end)
	end, { controller })

	local audioPlayback = useAudioPlayback(state ~= nil, state, {
		autoplay = true,
		looping = false,
	})

	useEffect(function()
		playback.pause()
		musicStore.search("", state3)
	end, { state3 })

	useEffect(function()
		if not audioPlayback.playback.isPlaying then
			setState(nil)
		end
	end, { audioPlayback.playback.isPlaying })

	local onActivated = useCallback(function()
		playback.play()
		playback.setMuted(false)
		controller.discardActiveTool()
	end, { controller, playback })

	local onMusicSelected = useCallback(function(p: number)
		local activeSession = controller.getActiveSession(false)
		if activeSession ~= nil then
			activeSession.update({ assetId = p, startTime = 0 })
		end
		setState(nil)
		setState2(true)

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
		setState2(false)
		playback.pause()
	end, { controller, playback })

	local onDone = useCallback(function()
		setState2(false)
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

	local togglePreviewMusic = useCallback(function(p: number)
		if state == p then
			setState(nil)
		else
			setState(p)
			audioPlayback.playback.play()
		end
	end, { state })

	local callback = useCallback(function()
		if state ~= nil then
			setState(nil)
		end
		musicStore.search(text, state3)
	end, { state, text, state3 })

	local onActivated2 = useCallback(function()
		musicStore.search(text, state3)
	end, { musicStore, text, state3 })

	if state2 and musicEdit ~= nil then
		return React.createElement(MusicEditor, {
			controller = controller,
			musicEdit = musicEdit,
			onBack = onBack,
			onDone = onDone,
			onStartTimeChanged = onStartTimeChanged,
		})
	end

	local duration = audioPlayback.timeline.duration
	local progress = if duration > 0 then audioPlayback.timeline.elapsed / duration else 0

	local fFlagMomentsCreationMusicSearchStateFix = GetFFlagMomentsCreationMusicSearchStateFix()

	local mapped = if #state4 > 0
		then Dash.map(state4, function(p, layoutOrder)
			return React.createElement(MusicPreviewItem, {
				key = p.AssetId,
				layoutOrder = layoutOrder,
				musicAssetId = p.AssetId,
				onMusicSelected = onMusicSelected,
				togglePreviewMusic = togglePreviewMusic,
				progress = if state == p.AssetId then progress else nil,
				isPreviewing = state == p.AssetId,
			})
		end)
		elseif fFlagMomentsCreationMusicSearchStateFix and state5 == "loading" then nil
		elseif fFlagMomentsCreationMusicSearchStateFix and state5 == "error"
		then {
			SearchError = React.createElement(Text, {
				LayoutOrder = 1,
				Text = creationFlowStrings.MusicSearchError,
				tag = "auto-y text-body-medium text-align-x-center content-action-emphasis",
			}),
			Retry = React.createElement(Button, {
				LayoutOrder = 2,
				onActivated = onActivated2,
				size = Foundation.Enums.InputSize.Small,
				text = creationFlowStrings.GeneralCtaRetry,
				variant = Foundation.Enums.ButtonVariant.Standard,
			}),
		}
		else {
			NoResults = React.createElement(Text, {
				LayoutOrder = if fFlagMomentsCreationMusicSearchStateFix then 1 else nil,
				Text = creationFlowStrings.MusicNoResults,

				tag = {
					["auto-y padding-top-large text-body-medium text-align-x-center content-action-emphasis"] = fFlagMomentsCreationMusicSearchStateFix,
					["text-body-medium text-align-x-center content-action-emphasis"] = not fFlagMomentsCreationMusicSearchStateFix,
				},
			}),
		}

	return React.createElement(View, {
		onActivated = function() end,
		Size = UDim2.fromScale(1, 2 / 3),
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "col align-x-center align-y-top gap-small position-bottom-center anchor-bottom-center size-full-0 radius-medium bg-surface-100",
		ZIndex = 5,
		padding = {
			top = UDim.new(0, tokens.Padding.Medium),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		},
	}, {
		ModalHeaderBar = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row flex-x-between align-x-center align-y-center size-full-0 auto-y" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					tag = "auto-xy text-heading-small text-align-x-left text-align-y-top text-truncate-end content-action-emphasis",
					Text = creationFlowStrings.EditingCtaMusic,
				}),

				CloseButton = React.createElement(View, {
					onActivated = onActivated,
					tag = "auto-xy padding-medium radius-medium",
					LayoutOrder = 2,
				}, {
					CloseIcon = React.createElement(Icon, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						name = "icons/navigation/close",
						Position = UDim2.fromScale(0.5, 0.5),
						style = tokens.Color.ActionEmphasis.Foreground,
						ZIndex = 2,
					}),
				}),
			}
		),

		SearchBar = React.createElement(TextInput, {
			iconLeading = MagnifyingGlass,
			text = text,
			placeholder = creationFlowStrings.GeneralSearchPlaceholder,
			label = "",
			onChanged = setText,
			onReturnPressed = callback,
			onFocusLost = callback,
			LayoutOrder = 2,
			width = UDim.new(1, 0),
		}),

		ScrollView = React.createElement(ScrollView, {
			flexItem = { FlexMode = Enum.UIFlexMode.Shrink },
			layout = {
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, tokens.Gap.Small),
			},
			LayoutOrder = 3,
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				scrollBarVisibility = ScrollBarVisibility.None,
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
			tag = "col align-x-left align-y-top size-full",
		}, mapped),
	})
end

return MusicOverlay