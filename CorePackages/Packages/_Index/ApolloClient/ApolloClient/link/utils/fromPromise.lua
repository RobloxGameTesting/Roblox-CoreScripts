local FromPromise = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)

local utilities = require(script.Parent.Parent.Parent.utilities)

local Observable = utilities.Observable

function FromPromise.fromPromise(object)
	return Observable.new(function(resolve)
		object:andThen(function(p)
			resolve:next(p)
			resolve:complete()
		end)
			:catch(function(err)
				resolve.error(resolve, err)
			end)
	end)
end

return FromPromise