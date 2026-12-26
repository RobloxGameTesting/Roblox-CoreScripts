local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Localization = require(ExpChat.Localization)

local FStringInExpChatRewriteLabelKey = require(ExpChat.Flags.FStringInExpChatRewriteLabelKey)

local mergeBindableScalar = require(ExpChat.ChatWindow.Helpers.mergeBindableScalar)

local function RewriteToggle(props)
	local tokens = Foundation.Hooks.useTokens()
	local localization = Localization.useLocalization({
		rewrittenLabelText = FStringInExpChatRewriteLabelKey,
		defaultRewrittenLabelText = "CoreScripts.TextChat.ChatWindow.RewrittenLabel",
	})
	local rewrittenLabelText
	if localization.rewrittenLabelText and localization.rewrittenLabelText ~= "" then
		rewrittenLabelText = localization.rewrittenLabelText
	else
		rewrittenLabelText = localization.defaultRewrittenLabelText
	end

	local mapped = props.textTransparency:map(function(value)
		return value < 1
	end)

	local visible = React.joinBindings({ mapped, props.isRewriteMenuOpen }):map(function(list)
		return list[1] and list[2]
	end)

	local visible2 = React.joinBindings({ mapped, props.isRewriteMenuOpen }):map(function(list)
		return list[1] and not list[2]
	end)

	return React.createElement(Foundation.View, {
		tag = "row align-y-center gap-xsmall size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
	}, {
		Label = React.createElement(Foundation.Text, {
			Text = "(" .. rewrittenLabelText .. ")",
			tag = "size-0-0 auto-xy text-caption-small text-align-x-left",
			LayoutOrder = 1,
			RichText = true,
			textStyle = {
				Color3 = tokens.Color.Content.Muted.Color3,
				Transparency = mergeBindableScalar(tokens.Color.Content.Muted.Transparency, props.textTransparency),
			},
			stroke = {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = mergeBindableScalar(0.5, props.textTransparency),
				Thickness = tokens.Stroke.Thin,
			},
		}),

		IconButtonUp = React.createElement(Foundation.IconButton, {
			size = Foundation.Enums.InputSize.XSmall,
			icon = Foundation.Enums.IconName.ChevronLargeUp,
			variant = Foundation.Enums.ButtonVariant.Utility,
			isCircular = true,
			LayoutOrder = 2,
			Visible = visible,
			onActivated = props.onActivated,
		}),

		IconButtonDown = React.createElement(Foundation.IconButton, {
			size = Foundation.Enums.InputSize.XSmall,
			icon = Foundation.Enums.IconName.ChevronLargeDown,
			variant = Foundation.Enums.ButtonVariant.Utility,
			isCircular = true,
			LayoutOrder = 3,
			Visible = visible2,
			onActivated = props.onActivated,
		}),
	})
end

return React.memo(RewriteToggle)