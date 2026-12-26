local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)
local Navigation = require(parent.Navigation)
local RoactUtils = require(parent.RoactUtils)

local useNavigation = Navigation.useNavigation
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)

local FFlagProfileInspectAndBuyKeepUpsellDialogOpen = require(ProfilePlatform.Flags.FFlagProfileInspectAndBuyKeepUpsellDialogOpen)

local FFlagSocialEnableProfileInspectAndBuyAnalyticsV2 = require(ProfilePlatform.Flags.FFlagSocialEnableProfileInspectAndBuyAnalyticsV2)
local FFlagEnableRecentActivityInspectAndBuy = require(parent.SharedFlags).FFlagEnableRecentActivityInspectAndBuy

local function useOpenRobuxUpsell(priceInRobux: number, callback)
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local profileWrapperContext = useProfileWrapperContext()

	return React.useCallback(
		function()
			local PurchasePromptLite = require(parent.PurchasePromptLite)
			local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay

			dispatch(PurchasePromptLite.Thunks.OpenCentralOverlayForUnifiedPurchasePrompt({
				productPayload = { kind = "RobuxUpsell" },
				purchaseAnalyticsMetadata = if FFlagSocialEnableProfileInspectAndBuyAnalyticsV2
					then { surface = PurchasePromptLite.Enums.ProductPurchaseSurface.Profile }
					else nil,

				purchaseCallbacks = {
					onFlowComplete = function()
						dispatch(closeCentralOverlay())
						local refreshRobuxBalance
						if profileWrapperContext.postPurchase then
							refreshRobuxBalance = profileWrapperContext.postPurchase.refreshRobuxBalance
						end

						if refreshRobuxBalance then
							refreshRobuxBalance()
						end
						if FFlagEnableRecentActivityInspectAndBuy and callback then
							callback()
						elseif not FFlagProfileInspectAndBuyKeepUpsellDialogOpen then
							navigation.goBack()
						end
					end,
					fetchProductInfo = function()
						return Promise.resolve({
							PriceInRobux = priceInRobux,
							IsForSale = true,
							Name = "RobuxUpsell",
						})
					end,
				},
			}))
		end,
		{
			dispatch,
			navigation,
			profileWrapperContext.postPurchase,
			priceInRobux,
			if FFlagEnableRecentActivityInspectAndBuy then callback else nil,
		}
	)
end

return useOpenRobuxUpsell