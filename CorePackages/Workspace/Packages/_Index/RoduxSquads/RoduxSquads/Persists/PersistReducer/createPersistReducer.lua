local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent
local Rodux = require(parent.Rodux)
local createInternalPersistManager = require(RoduxSquads.Persists.PersistManager).createInternalPersistManager
local createPersistManager = require(RoduxSquads.Persists.PersistManager).createPersistManager
local createPause = require(RoduxSquads.Persists.Actions).createPause
local createPersistAndUpdateState = require(RoduxSquads.Persists.Actions).createPersistAndUpdateState

local v = { isPaused = false }

local function createPersistReducer(p, callback)
	local flag = false
	local pause = createPause(p)
	local persistAndUpdateState = createPersistAndUpdateState(p)

	local internalPersistManager = createInternalPersistManager(p)
	local persistManager = createPersistManager(p, internalPersistManager)

	local isPaused = v.isPaused

	local v2

	if internalPersistManager then
		internalPersistManager.bindToStorage(function(p)
			v2 = p
		end)
		v2 = internalPersistManager.get()
	end

	local function fn(p, p2)
		if internalPersistManager and not flag then
			p = v2 or p
		end

		flag = true

		local v = p
		if persistAndUpdateState.name == p2.type then
			v = v2
		elseif not isPaused then
			v = callback(p, p2)
			if internalPersistManager and v ~= p then
				internalPersistManager.update(v)
			end
		end

		return v
	end

	local reducer = Rodux.createReducer(v, {
		[persistAndUpdateState.name] = function(_, _)
			isPaused = false
			return { isPaused = isPaused }
		end,
		[pause.name] = function(_, _)
			isPaused = true
			return { isPaused = isPaused }
		end,
	})

	return fn, reducer, persistManager
end

return createPersistReducer