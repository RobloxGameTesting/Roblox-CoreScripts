local CloudClientOffer = script:FindFirstAncestor("CloudClientOffer")
local parent = CloudClientOffer.Parent

local Promise = require(parent.Promise)

local FFlagLuaAppCloudClientSyncOfferEligibility = require(CloudClientOffer.Flags.FFlagLuaAppCloudClientSyncOfferEligibility)

local function parseReservationError(result)
	local text = tostring(result)
	local reason = string.match(text, "Ineligible:%s*(%w+)")
	if reason then
		return { kind = "Ineligible", reason = reason }
	end
	return { kind = "Unavailable", reason = string.match(text, "Unavailable:%s*(%w+)") or "Unknown" }
end

local function createCloudClientServiceAdapter(object)
	local function checkEligibility(p)
		return Promise.new(function(resolve, reject)
			local success, result = pcall(function()
				if FFlagLuaAppCloudClientSyncOfferEligibility then
					return object:CheckOfferEligibility(p.kind)
				end
				return object:CheckOfferEligibilityAsync(p.kind)
			end)

			if success then
				resolve(result == true)
			else
				reject(parseReservationError(result))
			end
		end)
	end

	local function makeReservation(p: string, p2)
		return Promise.new(function(resolve, reject)
			local number = tonumber(p)
			if number == nil then
				reject({ kind = "Unavailable", reason = "InvalidPlaceId" })
				return
			end
			local success, result = pcall(function()
				return object:MakeOfferReservationAsync(number, p2.kind)
			end)
			if success and type(result) == "string" and result ~= "" then
				resolve(result)
			else
				reject(parseReservationError(result))
			end
		end)
	end

	local function releaseReservation(p: string)
		pcall(function()
			object:ReleaseReservation(p)
		end)
	end

	local function reportDecision(a: string, b: string)
		pcall(function()
			object:ReportOfferDecision(a, b)
		end)
	end

	local function onReservationExpired(onReservationExpired2)
		local success, result = pcall(function()
			return object.ReservationExpired:Connect(onReservationExpired2)
		end)
		if success then
			return result
		end
		return {
			Disconnect = function() end,
		}
	end

	return {
		checkEligibility = checkEligibility,
		makeReservation = makeReservation,
		releaseReservation = releaseReservation,
		reportDecision = reportDecision,
		onReservationExpired = onReservationExpired,
	}
end

local function getCloudClientServiceAdapter()
	local success, result = pcall(function()
		return game:GetService("CloudClientService")
	end)
	return createCloudClientServiceAdapter(if success then result else nil)
end

return {
	createCloudClientServiceAdapter = createCloudClientServiceAdapter,
	getCloudClientServiceAdapter = getCloudClientServiceAdapter,
	parseReservationError = parseReservationError,
}