-- 3 of 4 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local ToPromise = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Promise = require(parent2.Promise)

local LuauPolyfill = require(parent2.LuauPolyfill)

local jsutilsInvariant = require(parent.jsutils.invariant)
local invariant = jsutilsInvariant.invariant

local utilities = require(script.Parent.Parent.Parent.utilities)

function ToPromise.toPromise(observable)
	local completed = false
	return Promise.new(function(resolve, reject)
		observable:subscribe({
			next = function(_self, data)
				if completed then
					invariant.warn("Promise Wrapper does not support multiple results from Observable")
				else
					completed = true
					resolve(data)
				end
			end,
			error = function(_, err)
				reject(err)
			end,
		})
	end):andThen(
		function(p)
			return Promise.delay(0):andThenReturn(p)
		end
	)
end

return ToPromise