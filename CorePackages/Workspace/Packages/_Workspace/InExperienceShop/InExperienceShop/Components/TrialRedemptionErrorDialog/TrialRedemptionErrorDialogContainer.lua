local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local ShopErrorDialog = require(InExperienceShop.Components.ShopErrorDialog)
local useTrialRedemptionErrorDialogViewModel = require(script.Parent.useTrialRedemptionErrorDialogViewModel)

local Provider = FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider

local function FocusNavigableShopErrorDialog(props)
	local focusNavigationService = React.useMemo(function()
		return ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	end, {})

	React.useEffect(function()
		return function()
			focusNavigationService:teardown()
		end
	end, { focusNavigationService })

	return React.createElement(
		ReactFocusNavigation.FocusNavigationContext.Provider,
		{ value = focusNavigationService },
		{
			Registry = React.createElement(Provider, nil, {
				Dialog = React.createElement(ShopErrorDialog, props),
			}),
		}
	)
end

local function TrialRedemptionErrorDialogContainer()
	local trialRedemptionErrorDialogViewModel = useTrialRedemptionErrorDialogViewModel()
	if trialRedemptionErrorDialogViewModel == nil then
		return nil
	end

	return React.createElement(FocusNavigableShopErrorDialog, trialRedemptionErrorDialogViewModel)
end

return TrialRedemptionErrorDialogContainer