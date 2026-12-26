local RoduxSquads = script:FindFirstAncestor("RoduxSquads")

local createInternalPersistManager = require(RoduxSquads.Persists.PersistManager.createInternalPersistManager)

local createPause = require(RoduxSquads.Persists.Actions).createPause
local createPersistAndUpdateState = require(RoduxSquads.Persists.Actions).createPersistAndUpdateState

local function createPersistManager(p, p2)
	if not p2 then
		return nil
	end

	return {
		reset = function()
			p2.update(nil)
		end,

		persistAndUpdateState = function(callback)
			local persistAndUpdateState = createPersistAndUpdateState(p)
			if persistAndUpdateState then
				callback(persistAndUpdateState())
			end
		end,

		pause = function(callback)
			local pause = createPause(p)
			if pause then
				callback(pause())
			end
		end,
	}
end

return createPersistManager