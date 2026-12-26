local GameHydrationReact = script:FindFirstAncestor("GameHydrationReact")
local parent = GameHydrationReact.Parent

local Signals = require(parent.Signals)
local DataHydration = require(parent.DataHydration)

local function toIds(items)
	local texts = {}
	if items == nil then
		return texts
	end
	local set = {}
	for _, item in items do
		local text = tostring(item)
		if not set[text] then
			set[text] = true
			table.insert(texts, text)
		end
	end
	return texts
end

local function sameIds(a, b): boolean
	if #a ~= #b then
		return false
	end
	local set = {}
	for _, key in a do
		set[key] = true
	end
	for _, key in b do
		if not set[key] then
			return false
		end
	end
	return true
end

local function subscribeGameIcons(data)
	local gameIconStore = DataHydration.Game.getGameIconStore(false)

	local signal, fn = Signals.createSignal(toIds(data.universeIds), sameIds)
	local current = {}

	local flag = true
	local effect = Signals.createEffect(function(p)
		local result = signal(p)
		local dict = {}
		if #result > 0 then
			local gameIcons = gameIconStore.getGameIcons(result, data.size)
			for k, gameIcon in gameIcons do
				local data2 = gameIcon.data(p)
				if data2 ~= nil then
					dict[k] = data2
				end
			end
		end
		current = dict

		if flag then
			flag = false
			return
		end
		data.onChange(dict)
	end)

	return {
		getCurrent = function()
			return current
		end,
		update = function(items)
			fn(toIds(items))
		end,
		dispose = effect,
	}
end

return subscribeGameIcons