local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local PersistStorage = require(RoduxSquads.Persists.PersistStorage.PersistStorage)

local function createInternalPersistManager(p)
	local storage = p.storage
	if not storage then
		return nil
	end

	return {
		update = function(item)
			return storage:setItem(item)
		end,

		get = function()
			return storage:getItem()
		end,

		bindToStorage = function(p)
			return storage:bindAndFire(p)
		end,
	}
end

return createInternalPersistManager