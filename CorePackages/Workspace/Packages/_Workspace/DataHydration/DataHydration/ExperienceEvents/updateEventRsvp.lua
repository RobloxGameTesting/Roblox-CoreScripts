local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId

local ExperienceEventsUrlBuilder = require(script.Parent.ExperienceEventsUrlBuilder)

local function updateEventRsvp(p: string, rsvpStatus: string)
	local localPlayerUserId = getLocalPlayerUserId()
	if not localPlayerUserId or localPlayerUserId <= 0 then
		return Promise.reject({
			ClientError = "Missing or invalid local player ID",
			message = "Cannot RSVP to event: missing or invalid local player ID",
		})
	end

	local rsvpUpdateUrl = ExperienceEventsUrlBuilder.buildRsvpUpdateUrl(tostring(p))

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end,
	})

	local v = {
		postBody = HttpService:JSONEncode({ rsvpStatus = rsvpStatus }),
	}
	return config(rsvpUpdateUrl, "POST", v)
end

return updateEventRsvp