local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)
local RobloxSubscriptionSignals = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionSignals)
local PromptState = require(RobloxSubscriptionPurchaseApp.Enums.PromptState)
local finalizeRobloxSubscriptionUpsellFlow = require(RobloxSubscriptionPurchaseApp.Actions.finalizeRobloxSubscriptionUpsellFlow)
local getRobloxSubscriptionMembershipConfig = require(RobloxSubscriptionPurchaseApp.Network.getRobloxSubscriptionMembershipConfig)
local MembershipConfigChangeCheck = require(RobloxSubscriptionPurchaseApp.Utils.MembershipConfigChangeCheck)
local FIntPlusUpgradePollingIntervalMs = require(RobloxSubscriptionPurchaseApp.Flags.FIntPlusUpgradePollingIntervalMs)

local function useMembershipConfigChangePoller()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	local ref = React.useRef(robloxSubscriptionStore)

	local signalState = SignalsReact.useSignalState(robloxSubscriptionStore.getPromptState)

	React.useEffect(function()
		if signalState ~= PromptState.SubscriptionStatusPolling then
			return nil
		end

		local current = ref.current
		local membershipConfigSnapshot = current.getMembershipConfigSnapshot()
		if membershipConfigSnapshot == nil then
			return nil
		end

		local flag = false
		local function isStillPolling(): boolean -- 2 equivalent calls inferred from this helper
			return not flag and current.getPromptState() == PromptState.SubscriptionStatusPolling
		end

		local function scheduleCheck() -- 1 equivalent call inferred from this helper
			task.delay(FIntPlusUpgradePollingIntervalMs / 1000, function()
				if not isStillPolling() then -- inferred equivalent call
					return
				end
				getRobloxSubscriptionMembershipConfig():andThen(function(p)
					if not isStillPolling() then -- inferred equivalent call
						return
					end
					if p ~= nil and MembershipConfigChangeCheck.isChanged(membershipConfigSnapshot, p) then
						local robloxSubscriptionSignals = RobloxSubscriptionSignals.get()
						robloxSubscriptionSignals.setHasRobloxSubscriptionUpgradedThisSession(true)

						if
							next(membershipConfigSnapshot) ~= nil
							and robloxSubscriptionSignals.getHasRobloxSubscription()
						then
							robloxSubscriptionSignals.setExistingSubscriptionUpgradedThisSession(true)
						end
						finalizeRobloxSubscriptionUpsellFlow(true)
						return
					end
					scheduleCheck()
				end)
			end)
		end
		scheduleCheck() -- inferred equivalent call

		return function()
			flag = true
		end
	end, { signalState })
end

return useMembershipConfigChangePoller