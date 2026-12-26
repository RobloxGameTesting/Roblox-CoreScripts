local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local Promise = require(parent.Promise)

local BulkPurchaseRequested = require(BulkPurchaseApp.Store.Actions.BulkPurchaseRequested)
local BulkPurchaseFailed = require(BulkPurchaseApp.Store.Actions.BulkPurchaseFailed)
local BulkPurchaseStarted = require(BulkPurchaseApp.Store.Actions.BulkPurchaseStarted)
local BulkPurchaseCountersEnum = require(BulkPurchaseApp.Enums.BulkPurchaseCountersEnum)
local ErrorCodeEnum = require(BulkPurchaseApp.Enums.ErrorCodeEnum)
local getAccount = require(BulkPurchaseApp.NetworkRequests.getAccount)
local reportBulkPurchaseRequestCounters = require(BulkPurchaseApp.Utils.reportBulkPurchaseRequestCounters)
local Types = require(BulkPurchaseApp.Store.Types)

local FFlagBulkPurchaseRemoveStartedAction = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseRemoveStartedAction)
local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)

local function InitiateBulkPurchaseFlow(player, p, p2, p3: number, p4: number, p5, p6, p7)
	return function(object)
		if FFlagAXAddOffersToBulkPurchase then
			object:dispatch(
				BulkPurchaseRequested(
					p,
					p2,
					p3,
					p4,
					p5,
					p6,
					p7
				)
			)
		else
			object:dispatch(BulkPurchaseRequested(
				p,
				p2,
				p3,
				p4,
				p5,
				p6
			))
		end

		reportBulkPurchaseRequestCounters(BulkPurchaseCountersEnum.BulkPurchaseRequestedCounter)
		if not FFlagBulkPurchaseRemoveStartedAction then
			local account = getAccount(player)
			local list = { account }
			return Promise.all(list)
				:andThen(function(_)
					object:dispatch(BulkPurchaseStarted(p3))
				end)
				:catch(function(_)
					object:dispatch(BulkPurchaseFailed(ErrorCodeEnum.Generic))
				end)
		end
	end
end

return InitiateBulkPurchaseFlow