local Moments = script:FindFirstAncestor("Moments")

local MessageBusService = game:GetService("MessageBusService")

local FFlagMomentsPostOutcomeShareAnalytics = require(Moments.Flags.FFlagMomentsPostOutcomeShareAnalytics)

local messageId = MessageBusService:GetMessageId("ToastNotifications", "MomentPostOutcomeShare")

local function listenForMomentShareBroadcast(data)
	local v
	local fn
	if FFlagMomentsPostOutcomeShareAnalytics then
		local dict = {}
		v = dict
		local sendrPostOutcomeToast = require(Moments.Components.PostFeedback.PostOutcome.sendrPostOutcomeToast)
		fn = sendrPostOutcomeToast.listen(function(data)
			local parsed = sendrPostOutcomeToast.parse(data)
			if parsed ~= nil and parsed.feedItemId ~= nil then
				dict[string.lower(parsed.feedItemId)] = {
					notificationId = data.notificationId,
					correlationId = parsed.correlationId,
				}
			end
		end)
	end

	local function onBroadcast(p)
		if data.shouldIgnore ~= nil and data.shouldIgnore() then
			return
		end
		local feedItemId = if type(p) == "table" then p.feedItemId else nil

		local shareMomentFromDeepLink = require(script.Parent.shareMomentFromDeepLink)
		if FFlagMomentsPostOutcomeShareAnalytics then
			local v2
			if v ~= nil and type(feedItemId) == "string" then
				v2 = v[string.lower(feedItemId)]
			end

			shareMomentFromDeepLink({
				feedItemId = if type(feedItemId) == "string" then feedItemId else nil,
				localize = data.localize,
				showAppToast = data.showToast,
				surface = "toast",
				notificationId = if v2 ~= nil then v2.notificationId else nil,
				correlationId = if v2 ~= nil then v2.correlationId else nil,
				universeId = if data.getUniverseId ~= nil then data.getUniverseId() else nil,
			})
		else
			shareMomentFromDeepLink({
				feedItemId = if type(feedItemId) == "string" then feedItemId else nil,
				localize = data.localize,
				showAppToast = data.showToast,
			})
		end
	end

	local connection = MessageBusService:Subscribe(messageId, onBroadcast, false, false)

	return function()
		connection:Disconnect()
		if FFlagMomentsPostOutcomeShareAnalytics and fn ~= nil then
			fn()
		end
	end
end

return listenForMomentShareBroadcast