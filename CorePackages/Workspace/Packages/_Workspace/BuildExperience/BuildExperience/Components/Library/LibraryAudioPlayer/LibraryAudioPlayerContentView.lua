local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local LibraryAudioScrubInput = require(script.Parent.LibraryAudioScrubInput)
local FFlagBuildExperienceLibraryAudioScrub = require(BuildExperience.Flags.FFlagBuildExperienceLibraryAudioScrub)

local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Image = Foundation.Image
local Slider = Foundation.Slider
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local function formatTime(seconds: number): string -- 2 equivalent calls inferred from this helper
	local clamped = math.max(0, math.floor(seconds))
	return `{math.floor(clamped / 60)}:{string.format("%02d", clamped % 60)}`
end

local function formatRemaining(x: number) -- 1 equivalent call inferred from this helper
	local rounded = math.ceil(x - 0.001)
	if rounded <= 0 then
		return formatTime(0) -- inferred equivalent call
	end

	return `-{formatTime(rounded)}` -- inferred equivalent call
end

local function LibraryAudioPlayerContentView(props)
	local tokens = Foundation.Hooks.useTokens()
	local scaledValue = Foundation.Hooks.useScaledValue(168)
	local isCompact = props.isCompact == true
	local value = props.elapsed:map(function(value: number): number
		if props.duration <= 0 then
			return 0
		end
		return math.clamp(value / props.duration, 0, 1)
	end)
	if FFlagBuildExperienceLibraryAudioScrub and props.progress ~= nil then
		value = props.progress
	end
	local children = React.createElement(Slider, {
		LayoutOrder = 1,
		value = value,
		onValueChanged = props.onSeek,
		onDragStarted = props.onSeekStarted,
		onDragEnded = props.onSeekEnded,
		isDisabled = props.onSeek == nil or props.duration <= 0,
		size = InputSize.XSmall,
		knobVisibility = Foundation.Enums.Visibility.Always,
		variant = Foundation.Enums.SliderVariant.Emphasis,
		testId = "Library.AudioPlayer.Timeline.Slider",
	})

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			["col align-x-center size-full-0 auto-y"] = true,
			["gap-small"] = isCompact,
			["gap-xxlarge"] = not isCompact,
		},
		testId = "Library.AudioPlayer",
	}, {
		Song = React.createElement(View, {
			LayoutOrder = 1,
			tag = {
				["gap-medium"] = true,
				["row align-y-center size-full-0 auto-y"] = isCompact,
				["col align-x-center auto-xy"] = not isCompact,
			},
		}, {
			Artwork = React.createElement(View, {
				LayoutOrder = 1,
				Size = if isCompact
					then UDim2.fromOffset(tokens.Size.Size_1600, tokens.Size.Size_1600)
					else UDim2.fromOffset(scaledValue, scaledValue),
				testId = "Library.AudioPlayer.Artwork",
				tag = "align-x-center align-y-center radius-large clip bg-shift-200",
			}, {
				Media = if props.thumbnail ~= nil and props.thumbnail ~= ""
					then React.createElement(Image, {
						Image = props.thumbnail,
						ScaleType = Enum.ScaleType.Fit,
						tag = "size-full",
					})
					else React.createElement(Icon, {
						name = IconName.MusicNote,
						size = IconSize.XLarge,
						style = tokens.Color.Content.Emphasis,
					}),
			}),
			Info = React.createElement(View, {
				LayoutOrder = 2,
				tag = {
					["col auto-y"] = true,
					fill = isCompact,
					["align-x-center size-full-0"] = not isCompact,
				},
			}, {
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.title,
					tag = {
						["size-full-0 auto-y text-heading-small content-emphasis"] = true,
						["text-align-x-left text-truncate-end"] = isCompact,
						["text-wrap text-align-x-center"] = not isCompact,
					},
				}),
				Artist = React.createElement(Text, {
					LayoutOrder = 2,
					Text = props.artist,
					tag = {
						["size-full-0 auto-y text-body-large text-truncate-end content-default"] = true,
						["text-align-x-left"] = isCompact,
						["text-align-x-center"] = not isCompact,
					},
				}),
			}),
		}),
		Controls = React.createElement(View, {
			LayoutOrder = 2,
			tag = {
				["col align-x-center size-full-0 auto-y"] = true,
				["gap-small"] = isCompact,
				["gap-medium"] = not isCompact,
			},
		}, {
			Timeline = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y", testId = "Library.AudioPlayer.Timeline" },
				{
					Slider = if FFlagBuildExperienceLibraryAudioScrub and props.scrubWithPointer
						then React.createElement(LibraryAudioScrubInput, {
							LayoutOrder = 1,
							isDisabled = props.onSeek == nil or props.duration <= 0,
							onScrubStarted = props.onSeekStarted,
							onScrub = props.onSeek,
							onScrubEnded = props.onSeekEnded,
						}, children)
						else children,

					Times = React.createElement(
						View,
						{ LayoutOrder = 2, tag = "row size-full-0 auto-y" },
						{
							Elapsed = React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.elapsed:map(formatTime),
								tag = "fill auto-y text-caption-large text-align-x-left content-default",
							}),
							Remaining = React.createElement(Text, {
								LayoutOrder = 2,
								Text = props.elapsed:map(function(value: number)
									return formatRemaining(props.duration - value) -- inferred equivalent call
								end),
								tag = "auto-xy text-caption-large content-default",
							}),
						}
					),
				}
			),
			PlayerControls = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "row align-x-center align-y-center auto-xy" },
				{
					Playback = React.createElement(IconButton, {
						LayoutOrder = 1,
						icon = if props.isPlaying then IconName.PauseLarge else IconName.PlayLarge,
						isCircular = true,
						onActivated = props.onTogglePlayback,
						size = InputSize.Large,
						testId = "Library.AudioPlayer.Playback",
						variant = ButtonVariant.Emphasis,
					}),
				}
			),
		}),
	})
end

return LibraryAudioPlayerContentView