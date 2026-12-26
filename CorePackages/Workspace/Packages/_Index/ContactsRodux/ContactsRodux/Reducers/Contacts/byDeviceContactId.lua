local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local Types = Package.Types
local Rodux = require(parent.Rodux)
local ReducerTypes = require(Types.ReducerTypes)
local ActionTypes = require(Types.ActionTypes)
local Actions = require(Package.Actions)
local DeviceContactsReceived = Actions.DeviceContactsReceived
local Dash = require(parent.Dash)
local DeviceContact = require(Package.Models.DeviceContact)

local v = {}

return function(_)
	return Rodux.createReducer(v, {
		[DeviceContactsReceived.name] = function(_, p)
			local payload = p.payload
			local values = {}
			Dash.forEach(payload, function(p)
				local formatted = DeviceContact.formatFromDevice(p)

				values[formatted.id] = formatted
			end)

			return values
		end,
	})
end