local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url
local SduiCapabilities = require(parent.SduiSharedUtilities).SduiCapabilities
local FFlagSduiCapabilityBindings = require(parent.SharedFlags).FFlagSduiCapabilityBindings

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "virtual-events/v1beta1/event-details-page",
})

local function getEventDetailsUrl(eventId: string)
	local v = { eventId = eventId }

	if FFlagSduiCapabilityBindings then
		local _ServiceContractsProto = require(parent.ServiceContractsProto)

		local list = { "CAPABILITY_SUPPORTS_EVENT_RSVP_FACE_PILE" }

		SduiCapabilities.addToQueryParams(v, list)
	end

	return UrlBuilder.addQueryString(urlBuilder(), v)
end

return getEventDetailsUrl