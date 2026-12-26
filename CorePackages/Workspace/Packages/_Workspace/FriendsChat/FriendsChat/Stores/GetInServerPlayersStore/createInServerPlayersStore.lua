local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Signals = require(parent.Signals)

local function createInServerPlayersStore(data)
	local function isLocalUser(p: number): boolean -- 2 equivalent calls inferred from this helper
		return p == data.getLocalUserId()
	end

	local texts = {}
	local set = {}
	for _, playerUserId in data.getPlayerUserIds() do
		if not isLocalUser(playerUserId) then -- inferred equivalent call
			table.insert(texts, tostring(playerUserId))
			if data.isBlocked(playerUserId) then
				set[tostring(playerUserId)] = true
			end
		end
	end
	local signal, fn = Signals.createSignal(texts)
	local signal2, fn2 = Signals.createSignal(set)

	local function setBlocked(p: number, blocked: boolean) -- 1 equivalent call inferred from this helper
		local text = tostring(p)
		fn2(function(dict)
			if (dict[text] == true) == blocked then
				return dict
			end
			local clone = table.clone(dict)
			if blocked then
				clone[text] = true
			else
				clone[text] = nil
			end
			return clone
		end)
	end

	local list = {
		data.onPlayerAdded(function(p: number)
			if isLocalUser(p) then -- inferred equivalent call
				return
			end
			setBlocked(p, data.isBlocked(p)) -- inferred equivalent call
			local text = tostring(p)
			fn(function(list)
				if table.find(list, text) ~= nil then
					return list
				end
				local clone = table.clone(list)
				table.insert(clone, text)
				return clone
			end)
		end),
		data.onPlayerRemoving(function(p: number)
			local text = tostring(p)
			fn(function(list)
				local index = table.find(list, text)
				if index == nil then
					return list
				end
				local clone = table.clone(list)
				table.remove(clone, index)
				return clone
			end)
		end),
		data.onBlockedStatusChanged(setBlocked),
	}

	local computed = Signals.createComputed(function(p)
		local result = signal2(p)
		local result2 = {}
		for _, v in signal(p) do
			if not result[v] then
				table.insert(result2, v)
			end
		end
		return result2
	end)

	return {
		getUserIds = computed,
		dispose = function()
			for _, item in list do
				item()
			end
			table.clear(list)
		end,
	}
end

return createInServerPlayersStore