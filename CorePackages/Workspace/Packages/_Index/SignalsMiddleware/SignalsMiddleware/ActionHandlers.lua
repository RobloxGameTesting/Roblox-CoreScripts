local parent = script.Parent.Parent
local SignalsExperimental = require(parent.SignalsExperimental)

local ActionHandlers = {}

function ActionHandlers.create()
	return {}
end

function ActionHandlers.register(self, key: string, callback)
	if not self[key] then
		self[key] = {}
	end
	table.insert(self[key], callback)
end

function ActionHandlers.handleAction(dict, p)
	local entry = dict[p.type]

	if not (entry and #entry > 0) then
		return
	end

	SignalsExperimental.batch(function()
		for _, fn in entry do
			fn(p)
		end
	end)
end

return ActionHandlers