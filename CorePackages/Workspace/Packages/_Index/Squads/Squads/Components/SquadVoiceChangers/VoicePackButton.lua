local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local Foundation = require(parent.Foundation)

local dependencies = require(Squads.dependencies)

local React = dependencies.React
local Cryo = dependencies.Cryo

local useTokens = Foundation.Hooks.useTokens

local v = {
	voicePackName = "",
	LayoutOrder = 1,
	isSelected = false,
	onActivated = function() end,
	isVoiceChangerActive = false,
}

local function getVoicePackSlug(voicePackName: string): string -- 1 equivalent call inferred from this helper
	return string.lower((string.gsub(voicePackName, "%s+", "-")))
end

local function VoicePackButton(props)
	local joined = Cryo.Dictionary.join(v, props)

	local testId
	if FFlagSquadsEnableFoundationTestIds then
		testId = joined.testId or `--social-squad-voice-changers--voice-pack-{getVoicePackSlug(joined.voicePackName)}` -- inferred equivalent call
	end

	local tokens = useTokens()
	local size = tokens.Size
	local size_1000 = size.Size_1000
	local size_600 = size.Size_600
	local size_400 = size.Size_400

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y radius-medium row align-x-left align-y-center gap-large padding-x-large padding-y-xsmall",
		LayoutOrder = joined.LayoutOrder,
		onActivated = joined.onActivated,
		testId = testId,
	}, {
		Label = React.createElement(Foundation.Text, {
			tag = "auto-xy fill text-align-x-left text-label-medium content-emphasis text-truncate-end text-no-wrap",
			LayoutOrder = 1,
			Text = joined.voicePackName,
			testId = if testId then `{testId}--label` else nil,
		}),

		RadioButtonContainer = React.createElement(Foundation.View, {
			Size = UDim2.new(0, 0, 0, size_1000),
			tag = "auto-x row align-x-right align-y-center",
			LayoutOrder = 2,
		}, {
			DefaultIcon = React.createElement(Foundation.Image, {
				tag = "bg-action-subtle content-emphasis anchor-center-center position-center-center",
				Image = "component_assets/circle_24_stroke_1",
				Size = UDim2.new(0, size_600, 0, size_600),
				testId = if testId then `{testId}--radio` else nil,
			}, {
				SelectedIcon = joined.isSelected and React.createElement(Foundation.Image, {
					tag = "bg-action-subtle content-emphasis anchor-center-center position-center-center",
					Image = "component_assets/circle_16",
					Size = UDim2.new(0, size_400, 0, size_400),
					testId = if testId then `{testId}--radio-selected` else nil,
				}),
			}),
		}),
	})
end

return VoicePackButton