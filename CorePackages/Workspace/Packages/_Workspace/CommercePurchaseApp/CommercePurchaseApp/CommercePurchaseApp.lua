local GuiService = game:GetService("GuiService")

local commercePurchaseApp = script:FindFirstAncestor("CommercePurchaseApp")
local parent = commercePurchaseApp.Parent
local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local ToastLite = require(parent.ToastLite)
local Toast = ToastLite.Components.Toast

local CommercePurchasePromptStateEnum = require(commercePurchaseApp.Enums.CommercePurchasePromptStateEnum)
local CommercePurchaseErrorContainer = require(commercePurchaseApp.Features.CommercePurchaseError.CommercePurchaseErrorContainer)
local ScreenSizeContext = require(parent.EconomyCommonCoreScriptHooks).ScreenSizeContext
local useBenefitStatusReceivedListenerEffect = require(commercePurchaseApp.Hooks.useBenefitStatusReceivedListenerEffect)

local useCommerceProductPurchaseRequestListenerEffect = require(commercePurchaseApp.Hooks.useCommerceProductPurchaseRequestListenerEffect)
local FocusNavigationModalSurface = require(parent.EconomyCommonCoreScriptHooks).FocusNavigationModalSurface
local usePurchaseBrowserClosedListenerEffect = require(commercePurchaseApp.Hooks.usePurchaseBrowserClosedListenerEffect)
local selectPromptState = require(commercePurchaseApp.Store.Selectors.selectPromptState)

local function CommercePurchaseApp()
	local state, setState = React.useState(Vector2.new(0, 0))
	local result = useSelector(selectPromptState)

	useBenefitStatusReceivedListenerEffect()
	usePurchaseBrowserClosedListenerEffect()
	useCommerceProductPurchaseRequestListenerEffect()

	React.useEffect(function()
		if result == CommercePurchasePromptStateEnum.None then
			GuiService.SelectedCoreObject = nil
		end
	end, { result })
	if result == CommercePurchasePromptStateEnum.None then
		return nil
	end
	return (React.createElement(
		ScreenSizeContext.Provider,
		{ value = state },
		React.createElement("ScreenGui", {
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
			ScreenInsets = Enum.ScreenInsets.None,
		}, {
			FocusNavigationEffects = React.createElement(
				FocusNavigationModalSurface,
				{ selectionGroupName = "CommercePurchaseApp" },
				{
					Error = if result == CommercePurchasePromptStateEnum.Error
						then React.createElement(CommercePurchaseErrorContainer)
						else nil,

					Toast = React.createElement(Toast),
				}
			),
		})
	))
end

return CommercePurchaseApp