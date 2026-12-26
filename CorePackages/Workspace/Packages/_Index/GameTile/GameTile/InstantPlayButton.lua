local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local useLocalization = require(parent.Localization).Hooks.useLocalization

local function InstantPlayButton(props)
	local localization = useLocalization({ play = "Feature.ExperienceDetails.PlayButtonText.Play" })

	return React.createElement(Button, {
		icon = if props.showIcon then IconName.PlayXlarge else nil,
		text = if props.showText then localization.play else nil,
		variant = ButtonVariant.SoftEmphasis,
		size = InputSize.Small,
		fillBehavior = FillBehavior.Fill,
		onActivated = props.onActivated,
	})
end

return React.memo(InstantPlayButton)