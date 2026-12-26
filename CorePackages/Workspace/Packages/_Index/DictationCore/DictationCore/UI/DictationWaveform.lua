local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens

local Waveform = require(script.Parent.Waveform)
local useTranscribedSamples = require(script.Parent.useTranscribedSamples)

local binding = React.createBinding({})

local function isItemTranscribed(transcribed, itemIdx: number): boolean -- 1 equivalent call inferred from this helper
	for _, item in transcribed do
		if itemIdx >= item.startIdx and itemIdx <= item.endIdx then
			return true
		end
	end
	return false
end

local function fadeInTransparency(age: number, fadeInTicks: number): number -- 2 equivalent calls inferred from this helper
	if age >= fadeInTicks then
		return 0
	end
	return 1 - age / fadeInTicks
end

local function compositeWithFade(transparency: number, fade: number): number -- 1 equivalent call inferred from this helper
	return transparency + fade * (1 - transparency)
end

local function DictationWaveform(props)
	local tokens = useTokens()
	local color3 = tokens.Color.Content.Emphasis.Color3
	local mutedColor3 = tokens.Color.Content.Muted.Color3
	local successColor3 = tokens.Color.System.Success.Color3

	local transcribedSamplesBinding = props.transcribedSamplesBinding or binding
	local transparencyValue = props.transparencyValue
	local fadeInTicks = props.fadeInTicks or 10

	local bindBarStyle = React.useCallback(
		function(sample)
			local state = {
				sample = sample,
				transcribed = transcribedSamplesBinding,
			}
			if transparencyValue ~= nil then
				state.fade = transparencyValue
			end
			return React.joinBindings(state):map(function(data)
				local sample = data.sample
				local transcribed = data.transcribed
				local color, transparency

				if sample.age == nil then
					color = mutedColor3
					transparency = 0.85
				elseif isItemTranscribed(transcribed, sample.itemIdx) then -- inferred equivalent call
					color = successColor3
					transparency = fadeInTransparency(sample.age, fadeInTicks) -- inferred equivalent call
				else
					color = color3
					transparency = fadeInTransparency(sample.age, fadeInTicks) -- inferred equivalent call
				end
				if data.fade ~= nil then
					transparency = compositeWithFade(transparency, data.fade) -- inferred equivalent call
				end
				return { color = color, transparency = transparency }
			end)
		end,
		{ color3, mutedColor3, successColor3, transcribedSamplesBinding, transparencyValue, fadeInTicks }
	)

	return React.createElement(Waveform, {
		isActive = props.isActive,
		audioDeviceInput = props.audioDeviceInput,
		onSample = props.onSample,
		bindBarStyle = bindBarStyle,
	})
end

return React.memo(DictationWaveform)