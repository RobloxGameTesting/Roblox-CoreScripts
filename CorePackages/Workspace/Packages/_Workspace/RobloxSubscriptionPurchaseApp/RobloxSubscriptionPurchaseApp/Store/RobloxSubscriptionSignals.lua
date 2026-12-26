local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Players = game:GetService("Players")
local Signals = require(parent.Signals)

local defineFastFlag = game:DefineFastFlag("AXSubscriptionSignalsPlayersServiceOverride", false)
local defineFastFlag2 = game:DefineFastFlag("RobloxSubscriptionGainRequiresSameUser", false)

local result
local currentPlayersServiceForTesting

local function getPlayersService() -- 1 equivalent call inferred from this helper
	if defineFastFlag and currentPlayersServiceForTesting ~= nil then
		return currentPlayersServiceForTesting
	end
	return Players
end

local function fn()
	local localPlayer = getPlayersService().LocalPlayer -- inferred equivalent call
	local hasRobloxSubscription = localPlayer.HasRobloxSubscription == true
	local signal, setHasRobloxSubscriptionForTesting = Signals.createSignal(hasRobloxSubscription)
	local signal2, setGainedRobloxSubscriptionThisSessionForTesting = Signals.createSignal(false)

	local signal3, setHasRobloxSubscriptionUpgradedThisSession = Signals.createSignal(false)

	local signal4, setExistingSubscriptionUpgradedThisSession = Signals.createSignal(false)

	local lastUserId = if defineFastFlag2 then localPlayer.UserId else nil

	local userIdChangedConnection = if defineFastFlag2
		then localPlayer:GetPropertyChangedSignal("UserId"):Connect(function()
			task.defer(function()
				lastUserId = localPlayer.UserId
			end)
		end)
		else nil

	local hasRobloxSubscriptionChangedConnection = localPlayer:GetPropertyChangedSignal("HasRobloxSubscription")
		:Connect(function()
			local hasRobloxSubscription = localPlayer.HasRobloxSubscription == true
			local result = signal()
			setHasRobloxSubscriptionForTesting(hasRobloxSubscription)
			if defineFastFlag2 then
				local userId = localPlayer.UserId
				local isLastUser = userId == lastUserId
				lastUserId = userId
				if hasRobloxSubscription and not result and isLastUser then
					setGainedRobloxSubscriptionThisSessionForTesting(true)
				end
			elseif hasRobloxSubscription and not result then
				setGainedRobloxSubscriptionThisSessionForTesting(true)
			end
		end)

	return {
		getHasRobloxSubscription = signal,
		getGainedRobloxSubscriptionThisSession = signal2,
		getHasRobloxSubscriptionUpgradedThisSession = signal3,
		setHasRobloxSubscriptionUpgradedThisSession = setHasRobloxSubscriptionUpgradedThisSession,
		getExistingSubscriptionUpgradedThisSession = signal4,
		setExistingSubscriptionUpgradedThisSession = setExistingSubscriptionUpgradedThisSession,
		setHasRobloxSubscriptionForTesting = setHasRobloxSubscriptionForTesting,
		setGainedRobloxSubscriptionThisSessionForTesting = setGainedRobloxSubscriptionThisSessionForTesting,
		cleanup = function()
			if hasRobloxSubscriptionChangedConnection then
				hasRobloxSubscriptionChangedConnection:Disconnect()
			end
			if userIdChangedConnection then
				userIdChangedConnection:Disconnect()
			end
		end,
	}
end

local RobloxSubscriptionSignals = {}

function RobloxSubscriptionSignals.get()
	if result == nil then
		result = Signals.createComputed(fn)(false)
	end
	return result
end

function RobloxSubscriptionSignals.setPlayersServiceForTesting(playersServiceForTesting)
	if defineFastFlag then
		currentPlayersServiceForTesting = playersServiceForTesting
	end
end

function RobloxSubscriptionSignals.cleanup()
	result = nil
	currentPlayersServiceForTesting = nil
end

return RobloxSubscriptionSignals