local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AXPartialPageModal = AvatarExperienceCommon.Components.AXPartialPageModal
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local function GoToCustomizeToEditPrompt(props)
	local localization = useLocalization({
		confirmButtonText = "Feature.Catalog.Action.Checkout.GoToCustomize",
		cancelButtonText = "Feature.Avatar.Action.Stay",
		titleText = "Feature.Catalog.Title.Checkout.GoToCustomizeTitle",
		bodyText = "Feature.Catalog.Label.Checkout.GoToCustomizeBody",
	})

	local callback = React.useCallback(function()
		props.navigation.dispatch(RoactNavigation.Actions.back(nil))
	end, { props.navigation })

	local onActivated = React.useCallback(function()
		callback()
		props.onConfirm()
	end, { props.onConfirm, callback })

	local callback2 = React.useCallback(function()
		callback()
	end, { callback })

	local function fn()
		return {
			ViewFrame = React.createElement(
				View,
				{ tag = "auto-y size-full-0 padding-bottom-xxlarge col align-x-left align-y-top" },
				{
					PromptBodyTitle = React.createElement(Text, {
						tag = "auto-xy padding-bottom-small text-align-x-left text-heading-small text-wrap",
						Text = localization.titleText,
						LayoutOrder = 2,
					}),
					PromptBodyText = React.createElement(Text, {
						tag = "auto-xy text-align-x-left text-truncate-end text-body-large text-wrap",
						Text = localization.bodyText,
						LayoutOrder = 3,
					}),
				}
			),
		}
	end

	return React.createElement(
		AXPartialPageModal,
		{
			onBackgroundPress = callback2,
			buttonStackProps = {
				rowLayout = false,
				buttons = {
					{
						props = {
							onActivated = onActivated,
							text = localization.confirmButtonText,
							variant = ButtonVariant.Emphasis,
							size = InputSize.Medium,
						},
					},
					{
						props = {
							onActivated = callback2,
							text = localization.cancelButtonText,
							variant = ButtonVariant.Standard,
							size = InputSize.Medium,
						},
					},
				},
			},
		},
		fn()
	)
end

return GoToCustomizeToEditPrompt