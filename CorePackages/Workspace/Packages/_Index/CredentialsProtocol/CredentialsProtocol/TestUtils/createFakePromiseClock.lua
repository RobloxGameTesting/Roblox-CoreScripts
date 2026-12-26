local CredentialsProtocol = script:FindFirstAncestor("CredentialsProtocol")
local parent = CredentialsProtocol.Parent

local Promise = require(parent.Promise)

local function createFakePromiseClock()
	local time = 0
	local set = {}
	local timeEvent = {
		Connect = function(_, key)
			set[key] = true
			return {
				Disconnect = function()
					set[key] = nil
				end,
			}
		end,
	}
	local getTime = Promise._getTime
	local _timeEvent = Promise._timeEvent

	local fakePromiseClock = {}

	function fakePromiseClock.install()
		function Promise._getTime()
			return time
		end
		Promise._timeEvent = timeEvent
	end

	function fakePromiseClock.restore()
		Promise._getTime = getTime
		Promise._timeEvent = _timeEvent
	end

	function fakePromiseClock.advance(seconds: number)
		time += seconds
		for k in table.clone(set) do
			k()
		end
	end

	return fakePromiseClock
end

return createFakePromiseClock