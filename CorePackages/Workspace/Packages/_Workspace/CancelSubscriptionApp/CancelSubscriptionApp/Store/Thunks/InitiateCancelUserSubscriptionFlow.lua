local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local getUserSubscriptionDetails = require(CancelSubscriptionApp.NetworkRequests.getUserSubscriptionDetails)
local CancelSubscriptionRequested = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionRequested)
local CancelSubscriptionStarted = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionStarted)
local CancelSubscriptionFailed = require(CancelSubscriptionApp.Store.Actions.CancelSubscriptionFailed)
local ErrorStateEnum = require(CancelSubscriptionApp.Enums.ErrorStateEnum)
local LocalizationService = game:GetService("LocalizationService")

local function InitiateCancelUserSubscriptionFlow(p, userId: string)
	return function(object)
		object:dispatch(CancelSubscriptionRequested(userId))

		local robloxLocaleId = LocalizationService.RobloxLocaleId
		local v = ErrorStateEnum.ErrorCancelling
		return getUserSubscriptionDetails(p, userId)
			:andThen(function(p)
				if
					p.SubscriptionState == Enum.SubscriptionState.SubscribedWillRenew
					or p.SubscriptionState == Enum.SubscriptionState.SubscribedRenewalPaymentPending
				then
					local formattedLocalTime = p.NextRenewTime:FormatLocalTime("LL", robloxLocaleId)
					object:dispatch(CancelSubscriptionStarted(userId, formattedLocalTime))
				else
					if
						p.SubscriptionState == Enum.SubscriptionState.NeverSubscribed
						or p.SubscriptionState == Enum.SubscriptionState.Expired
					then
						v = ErrorStateEnum.Unsubscribed
					elseif p.SubscriptionState == Enum.SubscriptionState.SubscribedWillNotRenew then
						v = ErrorStateEnum.Expiring
					end
					object:dispatch(CancelSubscriptionFailed(v, userId))
				end
			end)
			:catch(function(_)
				object:dispatch(CancelSubscriptionFailed(ErrorStateEnum.ErrorCancelling, userId))
			end)
	end
end

return InitiateCancelUserSubscriptionFlow