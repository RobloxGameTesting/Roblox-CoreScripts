local Players = game:GetService("Players")

local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local Signals = require(parent.Signals)

local FFlagLuaAppDismissUnlockUpsell = require(parent.SharedFlags).FFlagLuaAppDismissUnlockUpsell

local signal, fn = Signals.createSignal(false)

local function getIsAgeCheckUpsellDismissed(seconds)
	return signal(seconds)
end

local function setAgeCheckUpsellDismissed()
	fn(true)
end

local function getLocalPlayerUserId() -- 2 equivalent calls inferred from this helper
	local userId = Players.LocalPlayer and Players.LocalPlayer.UserId or nil
	if userId == nil or userId <= 0 then
		return nil
	end
	return userId
end

if FFlagLuaAppDismissUnlockUpsell then
	local lastLocalPlayerUserId = getLocalPlayerUserId() -- inferred equivalent call
	Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
		local localPlayerUserId = getLocalPlayerUserId() -- inferred equivalent call
		if localPlayerUserId ~= lastLocalPlayerUserId then
			lastLocalPlayerUserId = localPlayerUserId
			fn(false)
		end
	end)
end

return {
	getIsAgeCheckUpsellDismissed = getIsAgeCheckUpsellDismissed,
	setAgeCheckUpsellDismissed = setAgeCheckUpsellDismissed,
}