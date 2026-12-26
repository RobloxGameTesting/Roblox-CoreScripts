local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local initiateRobloxSubscriptionPurchase = RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase
local RobloxSubscriptionSignals = RobloxSubscriptionPurchaseApp.RobloxSubscriptionSignals
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local PlayabilityRodux = require(parent.PlayabilityRodux)
local PlayabilityStatusEnum = require(parent.DiscoveryTypes).PlayabilityStatusEnum

local FIntEarlyAccessPollIntervalSeconds = require(script.Parent.FIntEarlyAccessPollIntervalSeconds)
local FIntEarlyAccessMaxPollAttempts = require(script.Parent.FIntEarlyAccessMaxPollAttempts)

local text = game:DefineFastString("R20UniverseAccessTime", "")

local function resolveUnlockTimestamp(text: string, current: number): number? -- 1 equivalent call inferred from this helper
	local flag = string.sub(text, 1, 1) == "+"
	local number = tonumber(if flag then string.sub(text, 2) else text)
	if number == nil or number == 0 then
		return nil
	end
	return if flag then current + number else number
end

local function useGameJoinEarlyAccess(p, p2)
	local appPolicy = useAppPolicy(function(p)
		return not p.getDisableBlackbirdEntrypoints()
	end)

	local isPlusSubscriptionRequired = p2 ~= nil
		and p2.playabilityStatus == PlayabilityStatusEnum.PlusSubscriptionRequired

	local robloxSubscriptionSignals = RobloxSubscriptionSignals.get()
	local signalState = SignalsReact.useSignalState(robloxSubscriptionSignals.getGainedRobloxSubscriptionThisSession)

	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = DateTime.now().UnixTimestamp
	end

	local unlockTimestamp = if isPlusSubscriptionRequired then resolveUnlockTimestamp(text, ref.current) else nil -- inferred equivalent call

	local unlockRefetchTick, setUnlockRefetchTick = React.useState(0)
	React.useEffect(function()
		setUnlockRefetchTick(0)
		if unlockTimestamp == nil then
			return
		end

		local flag = false
		local thread
		local count = 0

		local function poll()
			if flag then
				return
			end
			count += 1
			setUnlockRefetchTick(count)
			if count < FIntEarlyAccessMaxPollAttempts then
				thread = task.delay(FIntEarlyAccessPollIntervalSeconds, poll)
			else
				thread = nil
			end
		end

		local timeLeft = math.max(unlockTimestamp - DateTime.now().UnixTimestamp, 0)
		thread = task.delay(timeLeft, poll)

		return function()
			flag = true
			if thread ~= nil then
				task.cancel(thread)
				thread = nil
			end
		end
	end, { unlockTimestamp })

	local openUpsell = React.useCallback(function()
		initiateRobloxSubscriptionPurchase(
			nil,
			nil,
			if p then tonumber(p) else nil,
			SurfaceName.GameJoinEarlyAccessUpsell,
			SurfaceContext.InApp
		)
	end, { p })

	return {
		isPendingUnlock = isPlusSubscriptionRequired and unlockRefetchTick > 0,
		unlockRefetchTick = unlockRefetchTick,
		unlockTimestamp = unlockTimestamp,
		showPlusUpsell = isPlusSubscriptionRequired and appPolicy,
		openUpsell = openUpsell,
		gainedSubscription = isPlusSubscriptionRequired and signalState,
	}
end

return useGameJoinEarlyAccess