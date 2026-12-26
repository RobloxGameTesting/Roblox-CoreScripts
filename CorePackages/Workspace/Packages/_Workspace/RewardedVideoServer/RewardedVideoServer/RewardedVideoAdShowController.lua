local AdService = game:GetService("AdService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
local Promise = require(parent.Promise)

local AdsRewardServiceApi = require(script.Parent.AdsRewardServiceApi)

local RewardedVideoAdShowController = {}
RewardedVideoAdShowController.__index = RewardedVideoAdShowController

function RewardedVideoAdShowController.new()
	local self = { adShowsByPlayer = {} }
	setmetatable(self, RewardedVideoAdShowController)
	return self
end

function RewardedVideoAdShowController:abandonAdShow(key, message: string, flag: boolean)
	self.adShowsByPlayer[key] = nil
	if flag then
		error(message, 0)
	end
	return Enum.ShowAdResult.InternalError, message
end

function RewardedVideoAdShowController:onShowRewardedVideoAd(p, productId: number, p2: number?)
	if self.adShowsByPlayer[p] then
		return Enum.ShowAdResult.AdAlreadyShowing
	end

	local adShow = { productId = productId, resolvePlayback = nil }
	self.adShowsByPlayer[p] = adShow

	local v, v2 = AdsRewardServiceApi.validateRewardAndPlacement(productId, p2)
	if not v then
		return self:abandonAdShow(p, `Reward validation failed - {v2}`, false)
	end

	if not v.isValidReward then
		return self:abandonAdShow(p, `Reward is invalid for product id {productId}`, true)
	end

	if p.Parent ~= Players then
		return self:abandonAdShow(p, "Player instance is null in validation callback", false)
	end

	if p2 ~= nil and not v.isValidPlacement then
		return self:abandonAdShow(
			p,
			`AdService:ShowRewardedVideoAdAsync - Invalid placementId '{p2}'`,
			true
		)
	end

	local success, result = pcall(function()
		AdService:PlayRewardedVideoAdOnClient(p, {
			productId = productId,
			productName = v.productName,
			imageAssetIdString = v.imageAssetIdString,
		}, p2 or v.defaultPlacementId)
	end)
	if not success then
		return self:abandonAdShow(p, `Failed to start playback - {result}`, false)
	end

	local promise = Promise.new(function(resolve)
		adShow.resolvePlayback = resolve
	end)
	return promise:expect()
end

function RewardedVideoAdShowController:onRewardedVideoAdResult(player, showAdResult, p: string, p2: string)
	local adShow = self.adShowsByPlayer[player]
	if not adShow or not adShow.resolvePlayback then
		return
	end

	self.adShowsByPlayer[player] = nil
	adShow.resolvePlayback(showAdResult)
	if showAdResult == Enum.ShowAdResult.ShowCompleted then
		task.spawn(function()
			if not RunService:IsStudio() then
				local success, result = AdsRewardServiceApi.grantAdReward(
					player.UserId,
					adShow.productId,
					p,
					p2
				)
				if not success then
					warn(`Failed to grant ad reward: {result}`)
					return
				end
			end

			AdService:CompleteRewardedVideoGrant(player.UserId, adShow.productId)
		end)
	end
end

function RewardedVideoAdShowController:onPlayerRemoving(key)
	local adShow = self.adShowsByPlayer[key]
	self.adShowsByPlayer[key] = nil
	if adShow and adShow.resolvePlayback then
		adShow.resolvePlayback(Enum.ShowAdResult.ShowInterrupted)
	end
end

return RewardedVideoAdShowController