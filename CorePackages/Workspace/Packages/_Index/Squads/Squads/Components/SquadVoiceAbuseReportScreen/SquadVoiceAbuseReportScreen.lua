local Squads = script:FindFirstAncestor("Squads")

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local ModelTypes = require(Squads.Common.ModelTypes)
local SquadVoiceAbuseReport = require(script.Parent.SquadVoiceAbuseReport)
local dependencies = require(Squads.dependencies)

local React = dependencies.React
local Foundation = dependencies.Foundation

local function SquadVoiceAbuseReportScreen(props)
	local navigation = props.navigation
	local param = navigation.getParam("reportData", nil)
	assert(param ~= nil, "SquadVoiceAbuseReportScreen requires reportData to be passed in")

	return React.createElement(Foundation.View, {
		Size = UDim2.new(1, 0, 1, 0),
		padding = UDim.new(0, 12),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		sizeConstraint = { MaxSize = Vector2.new(800, 450) },
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-abuse-report-screen" or nil,
	}, {
		abuseReportFlow = React.createElement(SquadVoiceAbuseReport, {
			reportData = param,
			onAbandon = navigation.pop,
			onComplete = navigation.pop,
		}),
	})
end

return SquadVoiceAbuseReportScreen