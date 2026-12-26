local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Icon = Foundation.Icon
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local TextInput = Foundation.TextInput
local View = Foundation.View

local MagnifyingGlass = BuilderIcons.Icon.MagnifyingGlass

local MusicEditor = require(MomentsCreationFlow.Components.MusicEditor)
local MusicPreviewItem = require(MomentsCreationFlow.Components.MusicPreviewItem)

local SearchMusic = require(MomentsCreationFlow.Thunks.SearchMusic)

local useAudioPlayback = MomentsCommon.Hooks.useAudioPlayback
local useCallback = React.useCallback
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useDispatch = MomentsCommon.Hooks.useDispatch
local useEffect = React.useEffect
local useMemo = React.useMemo
local useSelector = MomentsCommon.Hooks.useSelector
local useTokens = Foundation.Hooks.useTokens

local CreationFlowContext = require(MomentsCreationFlow.Context.CreationFlowContext)

local Constants = require(MomentsCreationFlow.Constants)
local CreationFlowLocalization = require(MomentsCreationFlow.Enums.CreationFlowLocalization)

local EventNames = require(MomentsCreationFlow.Analytics.EventNames)

local function MusicOverlay(props)
	local deviceInsets = useDeviceInsets()
	local dispatch = useDispatch()
	local tokens = useTokens()
	local text, setText = React.useState("")
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(nil)
	local creationFlow = React.useContext(CreationFlowContext)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CreationFlow.musicList
	end)

	local text2 = useMemo(function(): string?
		if state2 then
			return tostring(state2)
		end

		return nil
	end, { state2 })

	local audioPlayback = useAudioPlayback(state2 ~= nil, text2, {
		autoplay = true,
		looping = false,
	})

	useEffect(function()
		props.playbackController.playback.pause()
		dispatch(SearchMusic("", props.playbackController.timeline.timeLength))
	end, { props.playbackController.timeline.timeLength })

	useEffect(function()
		if not audioPlayback.playback.isPlaying then
			setState2(nil)
		end
	end, { audioPlayback.playback.isPlaying })

	local onMusicSelected = useCallback(function(p: number)
		props.onMusicUpdate({ assetId = p, startTime = 0 })
		props.playbackController.timeline.seek(0)
		setState2(nil)
		setState(true)

		creationFlow.fireEvent(EventNames.EditingFlowMusicSelected, { musicAssetId = tostring(p) })
	end, { props.onMusicUpdate })

	local onActivated = useCallback(function()
		props.onMusicDiscard()
		props.playbackController.playback.play()
		props.playbackController.volume.unmute()
	end, { props.onMusicDiscard })

	local onBack = useCallback(function()
		props.onMusicUpdate(nil)
		setState(false)
		props.playbackController.playback.pause()
	end, { props.onMusicUpdate })

	local onDone = useCallback(function()
		props.onMusicSave()
		setState(false)
		props.playbackController.playback.play()
		props.playbackController.volume.unmute()
	end, { props.onMusicSave })

	local togglePreviewMusic = useCallback(function(p: number)
		if state2 and state2 == p then
			setState2(nil)
		else
			setState2(p)
			audioPlayback.playback.play()
		end
	end, { state2 })

	local callback = useCallback(function()
		if state2 then
			setState2(nil)
		end
		dispatch(SearchMusic(text, props.playbackController.timeline.timeLength))
	end, { state2, text, props.playbackController.timeline.timeLength })

	local onStartTimeChanged = useCallback(function(startTime: number)
		if not props.musicEdit then
			return
		end

		props.onMusicUpdate({ assetId = props.musicEdit.assetId, startTime = startTime })
	end, { props.musicEdit, props.onMusicUpdate })

	if state then
		return React.createElement(MusicEditor, {
			playbackController = props.playbackController,
			musicEdit = props.musicEdit,
			onBack = onBack,
			onStartTimeChanged = onStartTimeChanged,
			onDone = onDone,
		})
	end

	return React.createElement(View, {
		onActivated = function() end,
		Size = UDim2.fromScale(1, 2 / 3),
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "align-x-center align-y-top anchor-bottom-center bg-surface-100 col gap-small position-bottom-center radius-medium size-full-0",
		ZIndex = 5,
	}, {
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, tokens.Padding.Medium),
			PaddingLeft = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			PaddingRight = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		}),

		ModalHeaderBar = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "align-x-center align-y-center auto-y flex-between row size-full-0" },
			{
				InspectTitle = React.createElement(Text, {
					LayoutOrder = 1,
					tag = "text-heading-small content-action-emphasis text-truncate-end text-align-x-left text-align-y-top auto-xy",
					Text = creationFlow.getLocalization(CreationFlowLocalization.EditingCtaMusic),
				}),

				CloseButton = React.createElement(View, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					onActivated = onActivated,
					Position = UDim2.fromScale(0.5, 0.5),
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

		SearchBar = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "align-x-center align-y-center col gap-small size-full-0 auto-y" },
			{
				Input = React.createElement(TextInput, {
					iconLeading = MagnifyingGlass,
					text = text,
					placeholder = creationFlow.getLocalization(CreationFlowLocalization.GeneralSearchPlaceholder),
					label = "",
					onChanged = setText,
					onReturnPressed = callback,
					onFocusLost = callback,
					LayoutOrder = 1,
					width = UDim.new(1, 0),
				}),
			}
		),

		ScrollView = React.createElement(
			ScrollView,
			{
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
				tag = "align-x-left align-y-top col size-full",
			},
			if result and #result > 0 then Dash.map(result, function(musicAssetId, layoutOrder)
				return React.createElement(MusicPreviewItem, {
					key = musicAssetId,
					layoutOrder = layoutOrder,
					musicAssetId = musicAssetId,
					onMusicSelected = onMusicSelected,
					togglePreviewMusic = togglePreviewMusic,
					progress = if state2 == musicAssetId
						then audioPlayback.timeline.elapsed / audioPlayback.timeline.duration
						else nil,

					isPreviewing = state2 == musicAssetId,
				})
			end) else {
				NoResults = React.createElement(Text, {
					Text = creationFlow.getLocalization(CreationFlowLocalization.MusicNoResults),
					tag = "text-body-medium content-action-emphasis text-align-x-center",
				}),
			}
		),
	})
end

return MusicOverlay