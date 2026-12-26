local ViewRecycler = script:FindFirstAncestor("ViewRecycler")

local Types = require(ViewRecycler.Core.Types)

local KeyUtils = require(script.Parent.KeyUtils)

local function fn() end

local function createArrayDataSource(p, callback)
	local clone = table.clone(p)
	local keysFor = KeyUtils.keysFor(clone, callback)
	return {
		getItemCount = function()
			return #clone
		end,
		getItem = function(key)
			return clone[key]
		end,
		getItemKey = function(key)
			return keysFor[key]
		end,
		getItems = function(a, b)
			return table.move(clone, a, b, 1, {})
		end,
		subscribe = function(_)
			return fn
		end,
	}
end

return createArrayDataSource