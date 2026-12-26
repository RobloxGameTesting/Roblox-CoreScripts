local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local useLocalization = require(parent.Localization).Hooks.useLocalization

local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)
local useFlyoutItemNavigation = require(script.Parent.Parent.Hooks.useFlyoutItemNavigation)

local function TermsPrivacyFooter(props)
	local itemInfo = FlyoutContentSettings.ItemInfo[FlyoutContentSettings.ItemType.Terms]
	local itemInfo2 = FlyoutContentSettings.ItemInfo[FlyoutContentSettings.ItemType.Privacy]

	local onActivated = useFlyoutItemNavigation(itemInfo, props.closeDrawer)
	local onActivated2 = useFlyoutItemNavigation(itemInfo2, props.closeDrawer)

	local localization = useLocalization({
		termsText = itemInfo.textKey,
		privacyText = itemInfo2.textKey,
	})

	return React.createElement(View, {
		tag = "row align-x-center align-y-center gap-xxlarge size-full-500 padding-x-xlarge",
		LayoutOrder = props.layoutOrder,
	}, {
		Terms = React.createElement(View, {
			tag = "auto-xy",
			onActivated = onActivated,
			testId = "--core-ui-flyout-terms",
			LayoutOrder = 1,
		}, {
			Label = React.createElement(Text, {
				tag = "auto-xy text-label-medium content-default",
				Text = localization.termsText,
			}),
		}),
		Privacy = React.createElement(View, {
			tag = "auto-xy",
			onActivated = onActivated2,
			testId = "--core-ui-flyout-privacy",
			LayoutOrder = 2,
		}, {
			Label = React.createElement(Text, {
				tag = "auto-xy text-label-medium content-default",
				Text = localization.privacyText,
			}),
		}),
	})
end

return TermsPrivacyFooter