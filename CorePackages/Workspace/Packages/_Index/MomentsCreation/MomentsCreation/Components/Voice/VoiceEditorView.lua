local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Text = Foundation.Text
local TextArea = Foundation.TextArea
local View = Foundation.View

local InputSize = Foundation.Enums.InputSize
local InputVariant = Foundation.Enums.InputVariant
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens

local AudioWaveformOverlay = require(MomentsCreation.Components.Voice.AudioWaveformOverlay)
local VideoTimeline = require(MomentsCreation.Components.VideoTimeline)
local VoiceActionBar = require(MomentsCreation.Components.Voice.VoiceActionBar)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local GetFFlagMomentsTTSStartTimePositioning = require(MomentsCreation.Flags.GetFFlagMomentsTTSStartTimePositioning)
local FFlagMomentsTTSCompactActionBar = require(MomentsCreation.Flags.FFlagMomentsTTSCompactActionBar)

local size = if FFlagMomentsTTSCompactActionBar then InputSize.Medium else InputSize.Large

local function VoiceEditorView(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()

	local isGenerating = props.isGenerating
	local isInputInvalid = props.isInputInvalid

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col align-x-center align-y-top gap-xlarge size-full-0 auto-y",
		padding = {
			top = UDim.new(0, tokens.Padding.XLarge),
			bottom = UDim.new(0, math.max(deviceInsets.bottom, tokens.Padding.XLarge)),
			left = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
			right = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
		},
	}, {
		Timeline = React.createElement(VideoTimeline, {
			playback = props.playback,
			capture = props.capture,
			interactive = true,
			dragOnly = GetFFlagMomentsTTSStartTimePositioning,
			onSeek = props.onTimelineSeek,
			playheadPosition = props.playheadPosition,
			layoutOrder = 1,
		}, {
			AudioWaveform = if props.showAudioWaveform
				then React.createElement(AudioWaveformOverlay, {
					audioDuration = props.audioDuration,
					videoDuration = props.videoDuration,
					startTime = props.startTime,
					dragDetectorRef = props.waveformDragDetectorRef,
					isSelected = props.waveformSelected,
					samples = props.waveformSamples,
				})
				else nil,
		}),

		ComposerSection = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "col size-full-0 auto-y" },
			{
				InputContainer = React.createElement(View, {
					LayoutOrder = 1,

					tag = {
						["col size-full-0 auto-y"] = props.showVoiceSelector,
						["size-full-0 auto-y"] = not props.showVoiceSelector,
					},
					stroke = {
						Color = if isInputInvalid
							then tokens.Color.System.Alert.Color3
							else tokens.Color.Stroke.Emphasis.Color3,
						Transparency = if isInputInvalid then 0 else tokens.Color.Stroke.Emphasis.Transparency,
						Thickness = tokens.Stroke.Standard,
					},
					cornerRadius = UDim.new(0, tokens.Radius.Medium),
					onAbsoluteSizeChanged = props.onComposerResize,
					ref = props.composerContainerRef,
				}, {
					Composer = React.createElement(TextArea, {
						LayoutOrder = 1,
						text = props.text,
						width = UDim.new(1, 0),
						placeholder = props.placeholderText,
						numLines = props.numLines,
						label = "",

						size = InputSize.Medium,
						variant = InputVariant.Utility,
						onChanged = props.onTextChanged,
						onFocusLost = props.onTextBoxFocusLost,
						isDisabled = isGenerating,
						textBoxRef = props.textBoxRef,
					}),

					VoicePill = if props.showVoiceSelector
						then React.createElement(View, {
							LayoutOrder = 2,
							tag = "auto-xy",

							padding = {
								top = UDim.new(0, tokens.Padding.Small),
								bottom = UDim.new(0, tokens.Padding.Small),
								left = UDim.new(0, tokens.Padding.Small),
								right = UDim.new(0, tokens.Padding.Small),
							},
						}, {
							Pill = React.createElement(View, {
								ref = props.voiceSelectorButtonRef,
								onActivated = props.onOpenVoiceSelector,
								stateLayer = { affordance = StateLayerAffordance.Background },
								tag = "row align-y-center gap-small auto-xy radius-circle bg-surface-300",
								padding = {
									top = UDim.new(0, tokens.Padding.Small),
									bottom = UDim.new(0, tokens.Padding.Small),
									left = UDim.new(0, tokens.Padding.Medium),
									right = UDim.new(0, tokens.Padding.Medium),
								},
							}, {
								Label = React.createElement(Text, {
									LayoutOrder = 1,
									tag = "auto-xy text-label-small content-emphasis",
									Text = props.selectedVoiceName or "",
								}),
								Chevron = React.createElement(Icon, {
									LayoutOrder = 2,
									name = BuilderIcons.Icon.ChevronSmallDown,
									size = Foundation.Enums.IconSize.Small,
									style = tokens.Color.Content.Default,
								}),
							}),
						})
						else nil,
				}),

				HelperRow = React.createElement(View, {
					LayoutOrder = 2,
					tag = "row flex-x-between align-y-center size-full-0 auto-y",
					padding = { top = UDim.new(0, tokens.Gap.Small) },
				}, {
					HelperText = React.createElement(Text, {
						LayoutOrder = 1,
						tag = {
							["auto-xy text-caption-small content-alert"] = isInputInvalid,
							["auto-xy text-caption-small content-default"] = not isInputInvalid,
						},
						Text = props.helperText,
					}),

					CharCount = React.createElement(Text, {
						LayoutOrder = 2,
						tag = {
							["auto-xy text-caption-small content-alert"] = props.isOverLimit,
							["auto-xy text-caption-small content-default"] = not props.isOverLimit,
						},
						Text = `{props.charCount} / {props.maxChars}`,
					}),
				}),
			}
		),

		ActionButton = if props.showDelete
			then React.createElement(VoiceActionBar, {
				layoutOrder = 3,
				onDelete = props.onDelete,
				primaryRef = props.createButtonRef,
				deleteRef = props.deleteButtonRef,
				primaryText = if props.showSave then props.saveText else isGenerating and "" or props.createText,
				primaryOnActivated = if props.showSave then props.onSave else props.onCreateVoiceover,
				primaryIsDisabled = not props.showSave and not props.canGenerate and not isGenerating,
				primaryIsLoading = not props.showSave and isGenerating,
				primaryVariant = if props.showSave or props.canGenerate or isGenerating
					then Foundation.Enums.ButtonVariant.Emphasis
					else Foundation.Enums.ButtonVariant.Standard,
			})
			elseif props.showSave then React.createElement(Button, {
				fillBehavior = Foundation.Enums.FillBehavior.Fill,
				LayoutOrder = 3,
				onActivated = props.onSave,
				size = size,
				text = props.saveText,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				width = UDim.new(1, 0),
			})
			else React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 0),
				ref = props.createButtonRef,
			}, {
				Button = React.createElement(Button, {
					fillBehavior = Foundation.Enums.FillBehavior.Fill,
					isDisabled = not props.canGenerate and not isGenerating,
					isLoading = isGenerating,
					onActivated = props.onCreateVoiceover,
					size = size,
					text = isGenerating and "" or props.createText,
					variant = if props.canGenerate or isGenerating
						then Foundation.Enums.ButtonVariant.Emphasis
						else Foundation.Enums.ButtonVariant.Standard,
					width = UDim.new(1, 0),
				}),
			}),
	})
end

return VoiceEditorView