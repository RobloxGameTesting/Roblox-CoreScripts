local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local AppContext = require(PurchasePrompt.Utils.AppContext)
local PromptState = require(PurchasePrompt.Enums.PromptState)
local WindowState = require(PurchasePrompt.Enums.WindowState)

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local RobloxSubscriptionFlowCompleteReason = RobloxSubscriptionPurchaseApp.RobloxSubscriptionFlowCompleteReason
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local PurchaseClientSessionIdType = RobloxSubscriptionPurchaseApp.PurchaseClientSessionIdType

local function startRobuxUpsellPlusPurchase(data)
	data.setPromptState(PromptState.BlackbirdUpsellInProgress)
	data.setWindowState(WindowState.Suspended)

	local clientSessionId
	if type(data.purchaseFlowUUID) == "string" and data.purchaseFlowUUID ~= "" then
		clientSessionId = {
			clientSessionIdType = PurchaseClientSessionIdType.PurchaseFlowUUID,
			clientSessionId = data.purchaseFlowUUID,
		}
	end

	RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
		{ showBackButton = true },
		{
			onFlowComplete = function(p)
				if data.onFlowEnded then
					data.onFlowEnded()
				end
				if p == RobloxSubscriptionFlowCompleteReason.UpsellPurchaseSucceeded then
					if data.onRobloxSubscriptionUpsellSuccess then
						data.onRobloxSubscriptionUpsellSuccess()
					end
					data.retryPurchaseAfterUpsell()
				else
					data.completeRequest()
				end
			end,
			onBackButtonActivated = function()
				if data.onFlowEnded then
					data.onFlowEnded()
				end
				data.setPromptState(PromptState.RobuxUpsell)
				data.setWindowState(WindowState.Shown)
			end,
		},
		nil,
		SurfaceName.InGameRobuxUpsell,
		if AppContext.get() == AppContext.Enum.IN_APP then SurfaceContext.InApp else SurfaceContext.InGame,
		nil,
		if clientSessionId then { clientSessionId = clientSessionId } else nil
	)
end

return startRobuxUpsellPlusPurchase