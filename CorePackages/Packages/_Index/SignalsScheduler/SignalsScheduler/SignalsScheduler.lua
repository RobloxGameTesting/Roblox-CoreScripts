local parent = script.Parent.Parent
local SignalsFlags = require(parent.SignalsFlags)
local SignalsSchedulerResetStateAfterErrors = SignalsFlags.SignalsSchedulerResetStateAfterErrors

local flag = false

local list = {}

local function noop() end

local callback = noop
local callback2 = noop
local hasKey = false

local function setHooks(hooks)
	local hooks2 = if hooks ~= nil then hooks else {}
	callback = hooks2.onBatch or noop
	callback2 = hooks2.onContinuations or noop
	hasKey = next(hooks2) ~= nil
end

local function runWork() -- 1 equivalent call inferred from this helper
	local i = 1
	while i <= #list do
		list[i]()
		i += 1
	end
end

local function runContinuations()
	local foundResult
	local i = 1
	while i <= #list do
		local success, result = xpcall(list[i], debug.traceback)
		if not success and foundResult == nil then
			foundResult = result
		end
		i += 1
	end

	return foundResult == nil, foundResult
end

local function batch(callback3)
	if flag then
		callback3()
	else
		flag = true

		if SignalsSchedulerResetStateAfterErrors then
			local success, result = xpcall(callback3, debug.traceback)
			local success2 = true
			local result2
			if hasKey and #list > 0 then
				success2, result2 = xpcall(callback, debug.traceback)
			end
			local success3, message = runContinuations()
			local success4 = true
			local result3
			if hasKey and #list > 0 then
				success4, result3 = xpcall(callback2, debug.traceback, #list)
			end

			table.clear(list)
			flag = false

			if not success then
				error(result, 0)
			end
			if not success2 then
				error(result2, 0)
			end
			if not success3 then
				error(message, 0)
			end
			if not success4 then
				error(result3, 0)
			end
		else
			callback3()
			if hasKey and #list > 0 then
				local success, result = xpcall(callback, debug.traceback)
				if not success then
					table.clear(list)
					flag = false
					error(result, 0)
				end
			end
			runWork() -- inferred equivalent call
			local success = true
			local result
			if hasKey and #list > 0 then
				success, result = xpcall(callback2, debug.traceback, #list)
			end

			table.clear(list)
			flag = false
			if not success then
				error(result, 0)
			end
		end
	end
end

local function flush()
	batch(function() end)
end

local function schedule(callback)
	table.insert(list, callback)
end

return {
	batch = batch,
	flush = flush,
	schedule = schedule,
	setHooks = setHooks,
}