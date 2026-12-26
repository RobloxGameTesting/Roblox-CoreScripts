local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local function createTopBarStore()
	local signal, fn = Signals.createSignal({})

	local dict = {}

	local function getScreenTopBar(key: string)
		if dict[key] == nil then
			dict[key] = Signals.createComputed(function(p)
				local result = signal(p)
				return result[key] or {}
			end)
		end
		return dict[key]
	end

	local function setScreenTopBar(key: string, screenTopBar)
		fn(function(dict)
			local union = Cryo.Dictionary.union(dict[key] or {}, screenTopBar)
			return Cryo.Dictionary.union(dict, { [key] = union })
		end)
	end

	local function clearScreenTopBar(key: string)
		fn(function(p)
			return Cryo.Dictionary.union(p, { [key] = {} })
		end)
	end

	local function resetStore()
		fn({})
	end

	return {
		getScreenTopBar = getScreenTopBar,
		setScreenTopBar = setScreenTopBar,
		clearScreenTopBar = clearScreenTopBar,
		resetStore = resetStore,
	}
end

return createTopBarStore