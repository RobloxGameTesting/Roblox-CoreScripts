local Package = script.Parent.Parent
local Types = Package.Types
local byContactId = require(Package.Reducers.Contacts.byContactId)
local byDeviceContactId = require(Package.Reducers.Contacts.byDeviceContactId)
local hasSentRequest = require(Package.Reducers.Contacts.hasSentRequest)
local ReducerTypes = require(Types.ReducerTypes)
local deviceContactToRobloxContact = require(Package.Reducers.Contacts.deviceContactToRobloxContact)

local v = {
	byContactId = {},
	byDeviceContactId = {},
	hasSentRequest = {},
	deviceContactToRobloxContact = {},
}

return function(p)
	local fn = byContactId(p)
	local fn2 = byDeviceContactId(p)
	local sentRequest = hasSentRequest(p)
	local fn3 = deviceContactToRobloxContact(p)

	return function(p, p2)
		local v2 = p or v
		return {
			byContactId = fn(v2.byContactId, p2),
			byDeviceContactId = fn2(v2.byDeviceContactId, p2),
			hasSentRequest = sentRequest(v2.hasSentRequest, p2),
			deviceContactToRobloxContact = fn3(
				v2.deviceContactToRobloxContact,
				p2
			),
		}
	end
end