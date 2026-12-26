local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Button = Foundation.Button
local Loading = Foundation.Loading
local View = Foundation.View

local EditorTopNav = require(MomentsCreation.Components.EditorTopNav)
local GradientBackdrop = MomentsCommon.Components.GradientBackdrop
local MusicPreviewItem = require(MomentsCreation.Components.MusicPreviewItem)
local Waveform = require(MomentsCreation.Components.Waveform)

local useCallback = React.useCallback
local useContext = React.useContext
local useEffect = React.useEffect
local useMemo = React.useMemo
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useToggleState = MomentsCommon.Hooks.useToggleState
local useTokens = Foundation.Hooks.useTokens
local useSignalBinding = SignalsReact.useSignalBinding

local useMusicEditorController = require(MomentsCreation.Hooks.useMusicEditorController)
local useMusicInfo = require(MomentsCreation.Hooks.useMusicInfo)

local Constants = require(MomentsCreation.Constants)
local DockedEditorContext = require(MomentsCreation.Contexts.DockedEditorContext)
local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)
local FFlagMomentsCreationMusicEditorRedesign = require(MomentsCreation.Flags.FFlagMomentsCreationMusicEditorRedesign)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local SegmentSelectorWidth = Constants.AudioWaveform.SegmentSelectorWidth

local udim = UDim2.new(0, 48, 1, 0)

local function MusicEditor(props)
	local playback = props.controller.preview.playback
	local tokens = useTokens()
	local deviceInsets = useDeviceInsets()
	local creationFlowStrings = useCreationFlowStrings()

	local toggleState = useToggleState(false)
	local toggleState2 = useToggleState(false)
	local ref = React.useRef(nil)

	local musicInfo = useMusicInfo(props.musicEdit.assetId)
	local duration = if musicInfo ~= nil and musicInfo.Duration ~= nil then musicInfo.Duration else 0

	local videoDuration, setVideoDuration = React.useState(playback.getDuration(false))
	useEffect(function()
		return Signals.createEffect(function(p)
			setVideoDuration(playback.getDuration(p))
		end)
	end, { playback })

	local callback = useCallback(function()
		playback.setMuted(true)
		playback.seek(0)
		playback.pause()
		toggleState2.enable()
	end, { playback, toggleState2.enable })

	local callback2 = useCallback(function()
		playback.setMuted(false)
		playback.play()
		toggleState2.disable()
	end, { playback, toggleState2.disable })

	local onWaveformReady = useCallback(function()
		if ref.current ~= props.musicEdit.assetId then
			ref.current = props.musicEdit.assetId
			playback.seek(0)
		end
		playback.setMuted(false)
		playback.play()
		toggleState.enable()
	end, { playback, props.musicEdit.assetId, toggleState.enable })

	useEffect(function()
		toggleState.disable()
	end, { props.musicEdit.assetId, toggleState.disable })

	local musicEditorController = useMusicEditorController(
		toggleState.enabled,
		callback2,
		callback,
		props.onStartTimeChanged,
		props.musicEdit,
		duration
	)

	local onAbsoluteSizeChanged
	if FFlagMomentsCreationMusicEditorRedesign then
		local dockedEditor = useContext(DockedEditorContext)

		onAbsoluteSizeChanged = useCallback(function(guiObject)
			dockedEditor.setDockedEditorHeight(guiObject.AbsoluteSize.Y)
		end, { dockedEditor })

		useEffect(function()
			return function()
				dockedEditor.setDockedEditorHeight(0)
			end
		end, { dockedEditor })
	end

	local waveformRef = musicEditorController.waveformRef
	local waveformPosition = musicEditorController.waveformPosition
	local waveformDisplayRef = musicEditorController.waveformDisplayRef

	local computed = useMemo(function()
		return Signals.createComputed(function(p): number
			local duration = playback.getDuration(p)
			if duration <= 0 then
				return 0
			end
			return math.clamp(playback.getPosition(p) / duration, 0, 1)
		end)
	end, { playback })
	local signalBinding = useSignalBinding(computed)

	local color3
	if FFlagMomentsCreationMusicEditorRedesign then
		color3 = tokens.Color.Surface.Surface_0.Color3
	else
		color3 = tokens.Color.Surface.Surface_100.Color3
	end

	local segmentSelector = React.createElement(
		View,
		{ LayoutOrder = 2, tag = "size-full-1600" },
		{
			Timeline = React.createElement(
				View,
				{ tag = "size-full-full clip", ZIndex = 1 },
				{
					DragDetector = React.createElement("UIDragDetector", {
						CursorIcon = "",

						DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine,
						ref = waveformRef,
						ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset,
					}),

					LeftGradientBackdrop = React.createElement(GradientBackdrop, {
						color3 = color3,
						rotation = 0,
						size = udim,
						startingTransparency = 0,
						zIndex = 2,
					}),

					RightGradientBackdrop = React.createElement(GradientBackdrop, {
						anchorPoint = Vector2.new(1, 0),
						color3 = color3,
						position = UDim2.fromScale(1, 0),
						rotation = 180,
						size = udim,
						startingTransparency = 0,
						zIndex = 2,
					}),

					WaveformContainer = React.createElement(View, {
						tag = "position-center-center anchor-center-center radius-medium",
						Size = UDim2.new(0, SegmentSelectorWidth, 1, 0),
					}, {
						WaveformDisplay = React.createElement(Waveform, {
							audioAssetId = props.musicEdit.assetId,
							position = waveformPosition:map(function(xScale)
								return UDim2.fromScale(xScale, 0.5)
							end),
							onWaveformReady = onWaveformReady,
							ref = waveformDisplayRef,
							videoDuration = videoDuration,
							zIndex = 1,
						}),
					}),
				}
			),

			SegmentOutline = React.createElement(View, {
				tag = "position-center-center anchor-center-center radius-medium",
				Size = UDim2.new(0, SegmentSelectorWidth, 1, -tokens.Size.Size_100),
				ZIndex = 2,
				stroke = {
					Color = tokens.Color.System.Contrast.Color3,
					Transparency = tokens.Color.System.Contrast.Transparency,
					Thickness = tokens.Stroke.Thick,
				},
			}, {
				Scrubber = if toggleState.enabled and not toggleState2.enabled
					then React.createElement(View, {
						tag = "anchor-center-center size-100-1900 radius-circle bg-system-contrast",
						Position = signalBinding:map(function(xScale)
							return UDim2.fromScale(xScale, 0.5)
						end),
					})
					else nil,

				LoadingIndicator = if not toggleState.enabled
					then React.createElement(Loading, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						size = Foundation.Enums.IconSize.Medium,
					})
					else nil,
			}),
		}
	)

	local musicPreviewItemWrapper = React.createElement(
		View,
		{
			tag = "size-full-0 auto-y",
			LayoutOrder = 3,

			padding = if FFlagMomentsCreationMusicEditorRedesign
				then {
					left = UDim.new(0, tokens.Padding.Large),
					right = UDim.new(0, tokens.Padding.Large),
				}
				else nil,
		},
		{
			MusicPreviewItem = React.createElement(MusicPreviewItem, {
				layoutOrder = 1,
				musicAssetId = props.musicEdit.assetId,
				isPreviewing = false,
			}),
		}
	)

	if FFlagMomentsCreationMusicEditorRedesign then
		return React.createElement(
			View,
			{ tag = "size-full", ZIndex = 5 },
			{
				TopNav = React.createElement(EditorTopNav, {
					onBack = props.onBack,
					onSave = props.onDone,
					backTestId = "--moments-creation-view-musiceditor-back",
					saveTestId = "--moments-creation-button-musiceditor-save",
				}),

				DockedPanel = React.createElement(View, {
					tag = "col align-x-center align-y-top gap-large position-bottom-center anchor-bottom-center size-full-0 auto-y radius-large bg-surface-0",
					onAbsoluteSizeChanged = onAbsoluteSizeChanged,
					padding = {
						top = UDim.new(0, tokens.Padding.XLarge),
						bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Small)),
						left = UDim.new(0, deviceInsets.left),
						right = UDim.new(0, deviceInsets.right),
					},
				}, {
					SegmentSelector = segmentSelector,
					MusicPreviewItemWrapper = musicPreviewItemWrapper,
				}),
			}
		)
	end

	return React.createElement(View, {
		tag = "col align-x-center align-y-top gap-large position-bottom-center anchor-bottom-center size-full-0 auto-y radius-medium bg-surface-100",
		ZIndex = 5,
		padding = {
			top = UDim.new(0, tokens.Padding.Small),
			bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.Small)),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.Large)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.Large)),
		},
	}, {
		Nav = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row flex-x-between align-x-center align-y-center gap-small size-full-0 auto-y" },
			{
				BackButton = React.createElement(Button, {
					ZIndex = 6,
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 1,
					text = creationFlowStrings.GeneralCtaBack,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = props.onBack,
					size = Foundation.Enums.InputSize.Medium,
				}),

				DoneButton = React.createElement(Button, {
					ZIndex = 6,
					fillBehavior = Foundation.Enums.FillBehavior.Fit,
					LayoutOrder = 2,
					text = creationFlowStrings.GeneralCtaDone,
					variant = Foundation.Enums.ButtonVariant.Text,
					onActivated = props.onDone,
					size = Foundation.Enums.InputSize.Medium,
				}),
			}
		),

		SegmentSelector = segmentSelector,
		MusicPreviewItemWrapper = musicPreviewItemWrapper,
	})
end

return MusicEditor