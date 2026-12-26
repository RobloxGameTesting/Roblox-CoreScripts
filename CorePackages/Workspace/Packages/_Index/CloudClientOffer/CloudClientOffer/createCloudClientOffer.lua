local CloudClientOffer = script:FindFirstAncestor("CloudClientOffer")
local parent = CloudClientOffer.Parent

local Signals = require(parent.Signals)

local CloudClientServiceAdapter = require(CloudClientOffer.CloudClientServiceAdapter)
local CloudClientExperiment = require(CloudClientOffer.CloudClientExperiment)

local createCloudClientSessionStore = require(CloudClientOffer.Stores.GetCloudClientSessionStore.createCloudClientSessionStore)
local FFlagLuaAppCloudClientOfferDryRun = require(CloudClientOffer.Flags.FFlagLuaAppCloudClientOfferDryRun)

local FFlagLuaAppCloudClientOfferSurvivesUnmount = require(CloudClientOffer.Flags.FFlagLuaAppCloudClientOfferSurvivesUnmount)

local FFlagLuaAppCloudClientOfferDecisionTelemetry = require(CloudClientOffer.Flags.FFlagLuaAppCloudClientOfferDecisionTelemetry)

local function getRefusalKey(kind: string, p: string): string -- 1 equivalent call inferred from this helper
	return `{kind}/{p}`
end

local function createCloudClientOffer(data)
	local service = data.service
	local experiment = data.experiment
	local session = data.session
	local candidates = data.candidates

	local signal, fn = Signals.createSignal(nil)
	local v
	local v2
	local v3
	local count = 0
	local lastValue
	local flag = false

	local function decide(p) -- 7 equivalent calls inferred from this helper
		local fn2 = v2
		v2 = nil
		v3 = nil
		if v ~= nil then
			v = nil
			fn(nil)
		end
		if fn2 ~= nil then
			fn2(p)
		end
	end

	local function releaseHeldOffer() -- 3 equivalent calls inferred from this helper
		local v4 = v
		if v4 ~= nil then
			service.releaseReservation(v4.reservationToken)
		end
	end

	local function tryCandidate(p: string, index: number, count2: number)
		local function isStale() -- 4 equivalent calls inferred from this helper
			return flag or count2 ~= count
		end
		local candidate = candidates[index]
		if candidate == nil then
			decide({ kind = "Local" }) -- inferred equivalent call
			return
		end
		local function tryNextCandidate() -- 3 equivalent calls inferred from this helper
			if not isStale() then -- inferred equivalent call
				tryCandidate(p, index + 1, count2)
			end
		end
		local refusalKey = getRefusalKey(candidate.kind, p) -- inferred equivalent call
		local v4 = { kind = candidate.kind }
		if session.isPlaceRefused(refusalKey) then
			tryNextCandidate() -- inferred equivalent call
		else
			local function onReserved(reservationToken: string)
				if isStale() then -- inferred equivalent call
					service.releaseReservation(reservationToken)
					return
				end
				local v5 = {
					kind = candidate.kind,
					reservationToken = reservationToken,
				}
				v = v5
				fn(v5)
				local fn2 = v3
				if fn2 ~= nil then
					fn2(v5)
				end
			end

			local function onReservationFailed(p)
				if isStale() then -- inferred equivalent call
					return
				end

				if FFlagLuaAppCloudClientOfferDryRun and p.kind == "Unavailable" and p.reason == "DryRun" then
					decide({ kind = "Local" }) -- inferred equivalent call
				else
					if p.kind == "Ineligible" then
						session.markPlaceRefused(refusalKey)
					end
					tryNextCandidate() -- inferred equivalent call
				end
			end

			service.checkEligibility(v4):andThen(function(flag: boolean)
				if isStale() then -- inferred equivalent call
					return
				end
				if not flag then
					tryNextCandidate() -- inferred equivalent call
					return
				end
				experiment.logExposure()
				if experiment.isTreatment() then
					service.makeReservation(p, v4):andThen(onReserved, onReservationFailed)
				else
					decide({ kind = "Local" }) -- inferred equivalent call
				end
			end, tryNextCandidate)
		end
	end

	local function request(p: string, callback, callback2)
		if FFlagLuaAppCloudClientOfferSurvivesUnmount then
			if flag or v ~= nil or v2 ~= nil and lastValue == p then
				return nil
			end
			lastValue = p
		elseif flag or v2 ~= nil then
			return nil
		end

		count += 1
		v2 = callback
		v3 = callback2
		tryCandidate(p, 1, count)
		return count
	end

	local function cancel(p: number)
		if flag or p ~= count or v ~= nil or v2 == nil then
			return
		end
		count += 1
		v2 = nil
		v3 = nil
	end

	local function cancelPending()
		if flag or v ~= nil or v2 == nil then
			return
		end
		count += 1
		v2 = nil
		v3 = nil
	end

	local function accept()
		local offer = v
		if flag or offer == nil then
			return
		end
		if FFlagLuaAppCloudClientOfferDecisionTelemetry then
			service.reportDecision(offer.reservationToken, "accepted")
		end
		decide({ kind = "Stream", offer = offer }) -- inferred equivalent call
	end

	local function decline()
		if flag or v == nil then
			return
		end
		if FFlagLuaAppCloudClientOfferDecisionTelemetry then
			service.reportDecision(v.reservationToken, "rejected")
		end
		releaseHeldOffer() -- inferred equivalent call
		decide({ kind = "Local" }) -- inferred equivalent call
	end

	local function dismiss()
		if flag or v == nil then
			return
		end
		if FFlagLuaAppCloudClientOfferDecisionTelemetry then
			service.reportDecision(v.reservationToken, "dismissed")
		end
		releaseHeldOffer() -- inferred equivalent call
		decide({ kind = "Stay", expired = false }) -- inferred equivalent call
	end

	local connection = service.onReservationExpired(function(reservationToken: string)
		local v4 = v
		if flag or v4 == nil or v4.reservationToken ~= reservationToken then
			return
		end
		decide({ kind = "Stay", expired = true }) -- inferred equivalent call
	end)

	local function dispose()
		flag = true
		v2 = nil
		v3 = nil
		releaseHeldOffer() -- inferred equivalent call
		v = nil
		connection:Disconnect()
	end

	return {
		getHeldOffer = signal,
		request = request,
		cancel = cancel,
		cancelPending = cancelPending,
		accept = accept,
		decline = decline,
		dismiss = dismiss,
		dispose = dispose,
	}
end

return createCloudClientOffer