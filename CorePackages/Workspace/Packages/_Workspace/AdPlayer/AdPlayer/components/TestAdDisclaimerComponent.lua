local AdPlayer = script:FindFirstAncestor("AdPlayer")
local parent = AdPlayer.Parent
local useLocalization = require(parent.Localization).Hooks.useLocalization
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text

local options = {
	eligibleDisclaimer = "CoreScripts.Ads.Label.RewardedVideoEligibleDisclaimer",
	ineligibleDisclaimer = "CoreScripts.Ads.Label.RewardedVideoIneligibleDisclaimer",
}

local function TestAdDisclaimerComponent(props)
	local localization = useLocalization(options)
	local tokens = useTokens()

	return React.createElement(Text, {
		tag = "bg-over-media-0 padding-medium radius-medium auto-xy text-body-large anchor-top-center",
		Position = UDim2.new(0.5, 0, 0, tokens.Gap.XLarge),
		Text = if props.isEligible then localization.eligibleDisclaimer else localization.ineligibleDisclaimer,
	})
end

return TestAdDisclaimerComponent