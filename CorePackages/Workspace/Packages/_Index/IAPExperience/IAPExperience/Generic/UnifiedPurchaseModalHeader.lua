local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text

local LocalizationService = game:GetService("LocalizationService")

local formatNumber = require(Package.Utility.formatNumber)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(Package.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements

local useRobuxText = require(Package.Generic.Hooks.useRobuxText)

local function UnifiedPurchaseModalHeader(props)
	local text = React.useMemo(function()
		return utf8.char(57346) .. " "
			.. formatNumber(LocalizationService.RobloxLocaleId, props.robuxBalanceAmount or 0)
	end, { props.robuxBalanceAmount, LocalizationService.RobloxLocaleId })

	if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
		text = useRobuxText(props.robuxBalanceAmount or 0)
	end
	return React.createElement(
		View,
		{ tag = "auto-xy align-y-center align-x-start row" },
		{
			LeftSide = React.createElement(View, {
				LayoutOrder = 1,
				tag = "row gap-small align-y-center align-x-start",
				Size = UDim2.new(0.5, 0, 1, 0),
			}, {
				RobuxAmount = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.titleText,
					tag = "auto-xy text-heading-small content-default text-align-x-left",
					testId = props.titleTestId,
				}),
			}),
			RightSide = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements and props.hideUserRobuxBalance
				then nil
				else React.createElement(View, {
					LayoutOrder = 2,
					tag = "row align-y-center align-x-right gap-large",
					Size = UDim2.new(0.5, 0, 1, 0),
				}, {
					RobuxPrice = React.createElement(Text, {
						LayoutOrder = 2,
						Text = text,
						tag = "auto-xy text-label-medium content-emphasis text-align-x-right",
						RichText = if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then true else nil,
					}),
				}),
		}
	)
end

return UnifiedPurchaseModalHeader