local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local GiftAllowanceView = require(script.Parent.Parent.GiftAllowance.GiftAllowanceView)
local GiftSheetLayoutView = require(script.Parent.Parent.GiftSheetLayout.GiftSheetLayoutView)
local GiftStateView = require(script.Parent.Parent.GiftState.GiftStateView)
local UserInfoPanelView = require(script.Parent.Parent.UserInfoPanel.UserInfoPanelView)

local Button = Foundation.Button
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant

local function GiftSendView(props)
	local allowance = props.allowance
	local savingsPresentation = props.savingsPresentation

	local content
	if props.state then
		content = React.createElement(GiftStateView, props.state)
	else
		content = React.createElement(
			View,
			{ tag = "col gap-medium size-full-0 auto-y" },
			{
				Allowance = if allowance
					then React.createElement(
						View,
						{ tag = "col size-full-0 auto-y", LayoutOrder = 1 },
						{
							Panel = React.createElement(GiftAllowanceView, allowance),
						}
					)
					else nil,

				UserInfo = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
					{
						Panel = React.createElement(UserInfoPanelView, props.userInfoProps),
					}
				),
				GiftPresentation = React.createElement(
					View,
					{ tag = "col size-full-0 auto-y", testId = "gift-send-presentation", LayoutOrder = 3 },
					props.giftPresentation
				),
				Savings = if savingsPresentation
					then React.createElement(
						View,
						{
							tag = "col size-full-0 auto-y padding-top-small",
							testId = "gift-send-savings",
							LayoutOrder = 4,
						},
						savingsPresentation
					)
					else nil,
			}
		)
	end

	local actions
	if props.state then
		actions = nil
	else
		actions = React.createElement(Button, {
			text = props.buyLabel,
			variant = ButtonVariant.Emphasis,
			width = UDim.new(1, 0),
			isLoading = props.isBuyLoading,
			isDisabled = props.isBuyDisabled,
			onActivated = props.onBuy,
			testId = "gift-send-buy",
		})
	end

	return React.createElement(GiftSheetLayoutView, {
		isOpen = props.isOpen,
		titleText = props.titleText,
		onBack = props.onBack,
		content = content,
		actions = actions,
		captionText = if props.state then nil else props.disclaimerText,
		onClose = props.onClose,
	})
end

return React.memo(GiftSendView)