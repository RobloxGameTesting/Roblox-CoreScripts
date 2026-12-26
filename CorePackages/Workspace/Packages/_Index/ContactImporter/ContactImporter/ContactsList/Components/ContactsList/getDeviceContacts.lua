local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)
local Dash = dependencies.Dash
local LocalTypes = require(ContactImporter.Common.LocalTypes)

local v = {}

local function fn(p)
	return p.byDeviceContactId or v
end

local function fn2(p) -- 1 equivalent call inferred from this helper
	return function(p2)
		local hasSentRequest = p.hasSentRequest or v

		return Dash.map(p2, function(p)
			return Dash.join(p, { hasSentRequest = hasSentRequest[p.id] })
		end)
	end
end

local function fn3(p)
	return Dash.map(p, function(p)
		return Dash.join(p, {
			phoneNumber = tostring(p.phoneNumbers[1]),
			phoneNumbers = Dash.None,
		})
	end)
end

local function fn4(p) -- 1 equivalent call inferred from this helper
	return function(p2)
		local values = {}

		Dash.forEach(p2, function(p3)
			if not p.deviceContactToRobloxContact or not p.deviceContactToRobloxContact[p3.id] then
				values[p3.id] = Dash.join(p3, { deviceContactId = p3.id, isMatchedContact = false, id = Dash.None })
			end
		end)

		return values
	end
end

local function fn5(p)
	return Dash.values(p)
end

local function stripLeadingWhitespace(contactName) -- 2 equivalent calls inferred from this helper
	return string.gsub(contactName, "^%s*(.*)$", "%1")
end

local function fn6(list)
	table.sort(list, function(a, b): boolean
		if a.contactName and b.contactName then
			local stripLeadingWhitespace2 = stripLeadingWhitespace(string.upper(a.contactName)) -- inferred equivalent call
			local stripLeadingWhitespace3 = stripLeadingWhitespace(string.upper(b.contactName)) -- inferred equivalent call
			if
				stripLeadingWhitespace2
				and stripLeadingWhitespace3
				and stripLeadingWhitespace2 ~= stripLeadingWhitespace3
			then
				return stripLeadingWhitespace2 < stripLeadingWhitespace3
			end
		end
		return a.deviceContactId < b.deviceContactId
	end)
	return list
end

return function(p)
	local v2 = p or v
	return Dash.pipe(
		fn,
		fn2(v2), -- inferred equivalent call
		fn3,
		fn4(v2), -- inferred equivalent call
		fn5,
		fn6
	)(v2 or {})
end