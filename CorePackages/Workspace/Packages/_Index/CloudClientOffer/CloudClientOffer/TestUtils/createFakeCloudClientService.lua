local CloudClientOffer = script:FindFirstAncestor("CloudClientOffer")
local parent = CloudClientOffer.Parent

local Promise = require(parent.Promise)

local CloudClientServiceAdapter = require(CloudClientOffer.CloudClientServiceAdapter)

local function createDeferred() -- 2 equivalent calls inferred from this helper
	local v = ({})
	local promise = Promise.new(function(resolve, reject)
		v.resolve = resolve
		v.reject = reject
	end)
	return promise, v
end

local function createFakeCloudClientService()
	local eligibilityChecks = {}
	local reservations = {}
	local releasedTokens = {}
	local reportedDecisions = {}
	local set = {}

	local function getExpiredListenerCount()
		local count = 0
		for _ in set do
			count += 1
		end
		return count
	end

	local function fireReservationExpired(p: string)
		for k in table.clone(set) do
			k(p)
		end
	end

	return {
		adapter = {
			checkEligibility = function(p)
				local deferred, v = createDeferred() -- inferred equivalent call
				table.insert(eligibilityChecks, {
					kind = p.kind,
					resolve = v.resolve,
					reject = v.reject,
				})
				return deferred
			end,
			makeReservation = function(placeId: string, p)
				local deferred, v = createDeferred() -- inferred equivalent call
				table.insert(reservations, {
					placeId = placeId,
					kind = p.kind,
					resolve = v.resolve,
					reject = v.reject,
				})
				return deferred
			end,
			releaseReservation = function(releasedToken: string)
				table.insert(releasedTokens, releasedToken)
			end,
			reportDecision = function(reservationToken: string, decision)
				table.insert(reportedDecisions, {
					reservationToken = reservationToken,
					decision = decision,
					wasReleased = table.find(releasedTokens, reservationToken) ~= nil,
				})
			end,
			onReservationExpired = function(callback)
				set[callback] = true
				return {
					Disconnect = function()
						set[callback] = nil
					end,
				}
			end,
		},

		eligibilityChecks = eligibilityChecks,
		reservations = reservations,
		releasedTokens = releasedTokens,
		reportedDecisions = reportedDecisions,
		getExpiredListenerCount = getExpiredListenerCount,
		fireReservationExpired = fireReservationExpired,
	}
end

return createFakeCloudClientService