local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local dependencies = require(Squads.dependencies)

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Cryo = require(parent.Cryo)

local useNavigation = dependencies.useNavigation

local SquadVoiceChangers = require(script.Parent.SquadVoiceChangers)

local v = {
	fillListWithExtraVoicePacks = false,
	enableTestingTheme = false,
}

function SquadVoiceChangerOverlay(p)
	local joined = Cryo.Dictionary.join(v, p)

	local navigation = useNavigation()
	local callback = React.useCallback(function()
		if navigation and navigation.pop then
			navigation.pop()
		end
	end, { navigation })

	local screenProps = navigation.getScreenProps("wideMode", false)

	return React.createElement(React.Fragment, nil, {
		AbsorbInput = React.createElement(Foundation.View, {
			tag = {
				["size-full anchor-center-center position-center-center"] = true,
				["bg-action-subtle"] = not joined.enableTestingTheme,
				["bg-action-soft-emphasis"] = joined.enableTestingTheme,
			},
			AutoButtonColor = false,
			BorderSizePixel = 0,
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			onActivated = callback,
			ZIndex = 1,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changer-overlay--backdrop" or nil,
		}),

		OverlayContainer = React.createElement(Foundation.View, {
			tag = {
				["bg-action-subtle no-clip"] = true,
				["anchor-center-center position-center-center"] = screenProps,
				["anchor-bottom-center position-bottom-center"] = not screenProps,
			},
			Size = if screenProps then UDim2.new(0.75, 0, 0.9, 0) else UDim2.new(1, 0, 0.9, 0),
			BorderSizePixel = 0,
			Selectable = true,
			onActivated = function() end,
			ZIndex = 2,
			testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changer-overlay" or nil,
		}, {
			SquadVoiceChangers = React.createElement(SquadVoiceChangers, {
				closeSquadVoiceChangers = callback,
				fillListWithExtraVoicePacks = joined.fillListWithExtraVoicePacks,
				enableTestingTheme = joined.enableTestingTheme,
			}),
		}),
	})
end

return SquadVoiceChangerOverlay