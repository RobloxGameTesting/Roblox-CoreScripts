local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local Foundation = require(parent.Foundation)
local Components = require(parent.DictationCore.Components)

local function DictationWaveformOverlay(props)
	return React.createElement(Foundation.View, {
		tag = "position-center-left anchor-center-left",
		Size = UDim2.new(1, 0, 0, props.lineHeight),
		Visible = props.isAudioActiveBinding,
		ZIndex = 3,
	}, {
		Waveform = React.createElement(Components.Waveform, {
			isActive = props.isAudioActive,
			audioDeviceInput = props.audioDeviceInput,
			onSample = props.onWaveformSample,
			transcribedSamplesBinding = props.transcribedSamplesBinding,
			transparencyValue = if ReactIs.isBinding(props.transparencyValue) then props.transparencyValue else nil,
		}),
	})
end

return React.memo(DictationWaveformOverlay)