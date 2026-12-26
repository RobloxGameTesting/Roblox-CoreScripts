local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Foundation = require(parent2.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local Localization = require(parent2.Localization)
local useLocalization = Localization.Hooks.useLocalization

local function RobuxUpsellModalFooter()
	local localization = useLocalization({
		DisclosurePayment = "IAPExperience.RobuxUpsell.Text.DisclosurePayment",
		DisclosureTerms = "IAPExperience.RobuxUpsell.Text.DisclosureTerms",
	})

	local tokens = useTokens()
	return React.createElement(Text, {
		Text = localization.DisclosurePayment .. " " .. localization.DisclosureTerms,
		tag = "content-muted text-caption-small size-full align-x-center padding-top-small",
	}, {
		UITextSizeConstraint = React.createElement("UITextSizeConstraint", {
			MaxTextSize = tokens.Typography.CaptionSmall.FontSize,
		}),
	})
end

return RobuxUpsellModalFooter