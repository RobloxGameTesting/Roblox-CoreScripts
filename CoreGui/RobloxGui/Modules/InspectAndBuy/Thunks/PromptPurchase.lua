local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local Analytics = require(Package.Services.Analytics)
local Constants = require(Package.Constants)
local SetItemBeingPurchased = require(Package.Actions.SetItemBeingPurchased)

local SendCounter = require(Package.Thunks.SendCounter)
local ReportPurchaseAttemptUnifiedEvent = require(Package.Thunks.ReportPurchaseAttemptUnifiedEvent)

local FFlagAXIaBSinglePurchaseUnifiedEvents = require(Package.Flags.FFlagAXIaBSinglePurchaseUnifiedEvents)
local defineFastFlag = game:DefineFastFlag("FixInspectAndBuyThirdPartySales", false)

local list = { Analytics }

local function PromptPurchase(player, p, p2, p3, p4, p5, flag)
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]

		local flag2 = p3 ~= nil and p ~= Constants.ItemType.Bundle
		local v = if FFlagAXIaBSinglePurchaseUnifiedEvents and flag2 then p5 else nil
		object:dispatch(SetItemBeingPurchased(player, p, v))

		if flag2 then
			MarketplaceService:PromptCollectiblesPurchase(
				Players.LocalPlayer,
				player,
				p2,
				p4,
				p3,
				p5
			)
			object:dispatch(SendCounter(Constants.Counters.PromptLimitedCollectiblesPurchase))
		elseif p == Constants.ItemType.Bundle then
			MarketplaceService:PromptBundlePurchase(Players.LocalPlayer, player)
			object:dispatch(SendCounter(Constants.Counters.PromptBundlePurchase))
		elseif p == Constants.ItemType.Asset then
			local flag3 = not flag
			if not defineFastFlag and p2 ~= nil and flag3 then
				MarketplaceService:PromptPurchase(Players.LocalPlayer, player, false)
				object:dispatch(SendCounter(Constants.Counters.PromptUnlimitedCollectiblePurchase))
			else
				MarketplaceService:PromptRobloxPurchase(player, false)
				object:dispatch(SendCounter(Constants.Counters.PromptRobloxPurchase))
			end
		else
			object:dispatch(SendCounter(Constants.Counters.PromptPurchaseUnknownItemType))
		end

		if FFlagAXIaBSinglePurchaseUnifiedEvents then
			object:dispatch(ReportPurchaseAttemptUnifiedEvent(player, p, v))
		else
			analytics2.reportPurchaseAttempt(p, player)
		end
	end)
end

return PromptPurchase