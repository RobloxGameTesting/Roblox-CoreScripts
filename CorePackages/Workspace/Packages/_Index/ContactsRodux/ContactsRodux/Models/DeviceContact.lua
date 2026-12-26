local parent = script.Parent.Parent
local parent2 = parent.Parent
local getMockName = require(script.Parent.getMockName)
local ContactTypes = require(script.Parent.Parent.Types.ContactTypes)
local Dash = require(parent2.Dash)

local DeviceContact = {}

function DeviceContact.new(options)
	DeviceContact.__index = DeviceContact

	local self = {
		id = options.id,
		phoneNumbers = options.phoneNumbers,
		contactName = options.contactName,
	}

	setmetatable(self, DeviceContact)

	return self
end

function DeviceContact.mock(p)
	local mockName = getMockName()
	local v = {
		id = mockName,
		contactName = mockName,
		phoneNumbers = { "123456" },
	}
	local joined = Dash.join(v, p)

	return DeviceContact.new(joined)
end

function DeviceContact.formatFromDevice(options)
	local firstname = options.firstname or ""
	local lastname = options.lastname or ""
	return DeviceContact.new({
		id = DeviceContact.generateId(options),
		contactName = firstname .. " " .. lastname,
		phoneNumbers = options.phonenumber,
	})
end

function DeviceContact.generateId(options)
	local firstname = options.firstname or ""
	local lastname = options.lastname or ""
	return firstname .. lastname .. tostring(options.phonenumber[1])
end

return DeviceContact