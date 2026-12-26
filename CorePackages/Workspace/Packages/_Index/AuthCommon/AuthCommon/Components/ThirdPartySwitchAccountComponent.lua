local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local DividerWithText = require(AuthCommon.Components.DividerWithText)
local FFlagLandingPageConsoleButtonVariants = require(parent.SharedFlags).FFlagLandingPageConsoleButtonVariants
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")

local View = Foundation.View
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

return function(props)
	local tokens = useTokens()
	local onActivated = React.useCallback(function()
		if props.onActivated then
			props.onActivated()
		end
		if ThirdPartyUserService then
			ThirdPartyUserService:ShowAccountPicker()
		end
	end, { props.onActivated })

	local localization = useLocalization({
		dividerText = props.dividerTextKey,
		labelText = props.labelTextKey,
	})

	local selection = {
		Selectable = not props.isDisabled,
		NextSelectionUp = props.nextSelectionUp,
	}

	if props.labelTextKey then
		local scale = tokens.Config.UI.Scale
		local tag = props.isDisabled and "content-inverse-default" or "content-emphasis"
		return React.createElement(View, {
			LayoutOrder = props.layoutOrder,
			layout = {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10 * scale),
			},
			tag = "auto-xy",
		}, {
			Label = React.createElement(Text, {
				LayoutOrder = 1,
				Text = localization.labelText,
				tag = "auto-xy text-title-medium content-default",
			}),
			SwitchAccountButton = React.createElement(View, {
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, tokens.Size.Size_1200),

				padding = Vector2.new(13 * scale, 0),
				ref = props.buttonRef,
				testId = "--auth-platform-account-switch-button",
				selection = selection,
				isDisabled = props.isDisabled,
				onActivated = onActivated,
				tag = "row align-y-center gap-small auto-x radius-medium bg-over-media-0",
			}, {
				Image = React.createElement(Image, {
					LayoutOrder = 1,
					Image = "rbxasset://textures/ui/Shell/Icons/PlatformLogo.png",
					Size = UDim2.fromOffset(tokens.Size.Size_600, tokens.Size.Size_600),
					tag = tag,
				}),
				TextWrapper = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "auto-xy padding-right-xsmall" },
					{
						Text = React.createElement(Text, {
							Text = props.thirdPartyUserName,
							tag = "auto-xy text-label-large " .. tag,
						}),
					}
				),
			}),
		})
	end

	local switchAccountButton
	if FFlagLandingPageConsoleButtonVariants and props.useFoundationButton then
		switchAccountButton = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "size-full-0 auto-y radius-medium bg-surface-0" },
			{
				Button = React.createElement(Button, {
					testId = "--auth-platform-account-switch-button",
					variant = ButtonVariant.Standard,
					size = InputSize.Large,
					width = UDim.new(1, 0),
					icon = "xbox",

					text = props.thirdPartyUserName,
					isDisabled = props.isDisabled,
					NextSelectionUp = props.nextSelectionUp,
					onActivated = onActivated,
					ref = props.buttonRef,
				}),
			}
		)
	end

	local text, text2

	if props.isDisabled then
		text = "stroke-muted"
		text2 = "content-inverse-default"
	else
		text = "stroke-action-subtle"
		text2 = "content-default"
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col align-x-center gap-xxlarge size-full-0 auto-xy",
	}, {
		Divider = React.createElement(DividerWithText, {
			layoutOrder = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			size = UDim2.new(1, 0, 0, 0),
			width = 0,
			height = 0,
			font = tokens.Typography.CaptionSmall.Font,
			fontSize = tokens.Typography.CaptionSmall.FontSize,
			color3 = tokens.Color.Content.Muted.Color3,
			transparency = tokens.Color.Content.Muted.Transparency,
			text = if localization then localization.dividerText else "",
			padding = tokens.Size.Size_800,
		}),
		SwitchAccountButton = switchAccountButton or React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_1200),
			tag = "row gap-medium align-y-center align-x-center radius-medium " .. text,
			ref = props.buttonRef,
			testId = "--auth-platform-account-switch-button",
			selection = selection,
			isDisabled = props.isDisabled,
			onActivated = onActivated,
		}, {
			Image = React.createElement(Image, {
				LayoutOrder = 0,
				Image = "rbxasset://textures/ui/Shell/Icons/PlatformLogo.png",
				Size = UDim2.fromOffset(tokens.Size.Size_400, tokens.Size.Size_400),
				tag = "align-x-center align-x-left align-y-center " .. text2,
			}),
			Text = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.thirdPartyUserName,
				tag = "auto-xy " .. text2,
			}),
		}),
	})
end