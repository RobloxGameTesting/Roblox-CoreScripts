local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function defaultSchedule(duration: number, callback)
	local thread = task.delay(duration, callback)
	return function()
		task.cancel(thread)
	end
end

local function createExperienceInviteRetryAfterStore(p)
	local schedule = p and p.schedule or defaultSchedule

	local sessionScopedSignal, fn = createSessionScopedSignal(nil)

	local fn2

	local function fn3() -- 2 equivalent calls inferred from this helper
		if fn2 then
			fn2()
			fn2 = nil
		end
	end

	local function unblock(p: string?)
		if p ~= nil and sessionScopedSignal(false) ~= p then
			return
		end
		fn3() -- inferred equivalent call

		fn(nil)
	end

	local function block(p: string, p2: number)
		fn3() -- inferred equivalent call

		if p2 <= 0 then
			fn(nil)
			return
		end

		fn(p)
		fn2 = schedule(p2, function()
			fn2 = nil
			fn(nil)
		end)
	end

	return {
		getBlockedSquadId = sessionScopedSignal,
		block = block,
		unblock = unblock,
	}
end

return createExperienceInviteRetryAfterStore