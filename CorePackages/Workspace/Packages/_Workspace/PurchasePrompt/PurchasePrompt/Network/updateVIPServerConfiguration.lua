local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local Promise = require(PurchasePrompt.Promise)
local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local types = require(PurchasePrompt.types)

local function expectField(key: string, p: string) -- 2 equivalent calls inferred from this helper
	return function(dict)
		if type(dict) ~= "table" or type(dict[key]) ~= p then
			return Promise.reject(PurchaseError.UnknownFailure)
		end
		return dict
	end
end

local function updateVIPServerConfiguration(p, p2: number, data)
	local v = { friendsAllowed = data.friendsAllowed }
	if #data.usersToAdd > 0 then
		local usersToAdd = {}
		for _, v2 in data.usersToAdd do
			table.insert(usersToAdd, tostring(v2))
		end
		v.usersToAdd = usersToAdd
	end

	local promises = { p.updateVIPServerPermissions(p2, v):andThen(expectField("friendsAllowed", "boolean")) } -- inferred equivalent call

	local name
	if data.name ~= nil then
		table.insert(
			promises,
			p.updateVIPServer(p2, { name = data.name }):andThen(expectField("name", "string")) -- inferred equivalent call
				:andThen(function(p)
					name = p.name
				end)
		)
	end

	return Promise.all(promises):andThen(function()
		return name
	end)
end

return updateVIPServerConfiguration