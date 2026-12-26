local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local useCountdownText = require(GamePlayButton.EarlyAccess.useCountdownText)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function useEarlyAccessCaption(p)
	local unlockTimestamp = if p then p.unlockTimestamp else nil
	local time = useCountdownText(unlockTimestamp)
	local localization = useLocalization({
		joinIn = { "Feature.RobloxSubscription.Action.JoinIn", time = time },
	})
	if time == "" then
		return nil
	end
	return localization.joinIn
end

return useEarlyAccessCaption