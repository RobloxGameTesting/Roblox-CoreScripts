local Package = script.Parent.Parent
local SignalsScheduler = require(Package.SignalsScheduler)
local SignalsFlags = require(Package.SignalsFlags)
local SignalsEffectCleanup = SignalsFlags.SignalsEffectCleanup
local SignalsCompactSignal = SignalsFlags.SignalsCompactSignal
local SignalsCompactComputed = SignalsFlags.SignalsCompactComputed
local SignalsCompactEffect = SignalsFlags.SignalsCompactEffect
local flush = SignalsScheduler.flush
local schedule = SignalsScheduler.schedule

local callUserSpace = require(script.Parent.callUserSpace)

local showInternals = false
local warnScopelessReads = false
local count = 0
local object = setmetatable({}, { __mode = "k" })

local function getDebugState(key)
	return object[key]
end
local function fn(message: string)
	warn(message)
end

local function configure(data)
	if data.showInternals ~= nil then
		showInternals = data.showInternals
	end
	if data.warnScopelessReads ~= nil then
		warnScopelessReads = data.warnScopelessReads
	end
	if data.report ~= nil then
		fn = data.report
	end
end

local function noop() end
local function noopReturningZero(): number
	return 0
end

local fn2 = noop
local fn3 = noop
local fn4 = noopReturningZero
local fn5 = noop
local fn6 = noopReturningZero
local fn7 = noop
local hasKey = false

local function setHooks(hooks)
	local hooks2 = if hooks ~= nil then hooks else {}
	hasKey = next(hooks2) ~= nil
	fn2 = hooks2.onSignalSet or noop
	fn3 = hooks2.onSignalNotify or noop
	fn4 = hooks2.beginComputedEval or noopReturningZero
	fn5 = hooks2.endComputedEval or noop
	fn6 = hooks2.beginEffectRun or noopReturningZero
	fn7 = hooks2.endEffectRun or noop
end

local v = table.freeze({ __mode = "k" })
local function createWeakSet(initialValue) -- 5 equivalent calls inferred from this helper
	return setmetatable(initialValue, v)
end

local function defaultEquals(a, b): boolean
	return a == b
end

local set = {}

local function reportScopelessRead()
	local info, line = debug.info(4, "sl")
	local text = `{tostring(info)}:{tostring(line)}`
	if set[text] == nil then
		set[text] = true
		fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
	end
end

local function isCallable(value): boolean
	if type(value) == "function" then
		return true
	end
	if type(value) == "table" then
		local metatable = getmetatable(value)
		return type(metatable) == "table" and typeof(metatable.__call) == "function"
	end
	return false
end

local function handleError(success: boolean, ...)
	if not success then
		error((...))
	end
end

local function handleScopeValidation(callback, success: boolean, ...)
	callback()
	handleError(success, ...)
	return ...
end

local function callUserSpaceWithScopeValidation(callback, callback2)
	local flag = true

	local function wrappedScope(callback)
		if not flag then
			error("attempted to use scope beyond scope's lifetime")
		end
		return callback2(callback)
	end

	local function kill()
		flag = false
	end

	return handleScopeValidation(kill, pcall(callUserSpace, callback, wrappedScope))
end

local fn8 = if _G.__SIGNALS_VALIDATION_ENABLED__ or _G.__DEV__ then callUserSpaceWithScopeValidation else callUserSpace

local function evaluateWithScope(a, b)
	if not warnScopelessReads then
		return fn8(a, b)
	end
	count += 1
	local success, result = xpcall(function()
		return fn8(a, b)
	end, debug.traceback)
	count -= 1
	if not success then
		error(result, 0)
	end
	return result
end

local function createSignal(value, callback, name: string?, p)
	local flag = false
	local lastTime = 0

	local value2
	local weakSet

	local v = if callback ~= nil then callback else defaultEquals
	local v2 = if showInternals then { name = name, version = 0, value = value } else nil

	local function ensureInitialized()
		if not flag then
			flag = true
			value2 = if typeof(value) == "function" then callUserSpace(value) else value
			lastTime = os.clock()
			weakSet = createWeakSet({}) -- inferred equivalent call
			if v2 then
				v2.version = lastTime
				v2.value = value2
				v2.observers = weakSet
			end
		end
	end

	local function source(callback, flag: boolean?)
		if callback ~= nil then
			if flag then
				weakSet[callback] = nil
			else
				weakSet[callback] = true
			end
			return 0
		end
		return lastTime
	end

	local function connectToScope(callback)
		if callback then
			local result = callback(source)

			if result ~= nil then
				weakSet[result] = true
			end
		elseif callback == nil and warnScopelessReads and count > 0 then
			local info, line = debug.info(4, "sl")
			local text = `{tostring(info)}:{tostring(line)}`
			if set[text] == nil then
				set[text] = true
				fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
			end
		end
	end

	local function notifyObservers()
		if hasKey then
			local count = 0
			for k in weakSet do
				k()
				count += 1
			end
			fn3(count)
		else
			for k in weakSet do
				k()
			end
		end
		table.clear(weakSet)
	end

	local function getter(callback)
		ensureInitialized()

		if callback then
			local result = callback(source)

			if result ~= nil then
				weakSet[result] = true
			end
		elseif callback == nil and warnScopelessReads and count > 0 then
			local info, line = debug.info(4, "sl")
			local text = `{tostring(info)}:{tostring(line)}`
			if set[text] == nil then
				set[text] = true
				fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
			end
		end

		return value2
	end

	local function setter(callback)
		ensureInitialized()
		local v3 = if typeof(callback) == "function" then callUserSpace(callback, value2) else callback
		if not callUserSpace(v, value2, v3) then
			if hasKey then
				fn2()
			end
			value2 = v3
			lastTime = os.clock()
			if v2 then
				v2.version = lastTime
				v2.value = value2
			end
			notifyObservers()
			if p == nil or p.flushOnSet ~= false then
				flush()
			end
		end
	end

	if v2 then
		object[getter] = v2
	end
	return getter, setter
end

local function ensureCompactInitialized(versions)
	if not versions[1] then
		versions[1] = true
		local version = versions[5]
		versions[2] = if typeof(version) == "function" then callUserSpace(version) else version
		versions[5] = nil
		versions[3] = os.clock()
		local version2 = versions[9]
		if version2 then
			versions[4] = createWeakSet({}) -- inferred equivalent call
			version2.version = versions[3]
			version2.value = versions[2]
			version2.observers = versions[4]
		end
	end
end

local function compactObservers(list) -- 3 equivalent calls inferred from this helper
	local v = list[4]
	if v == nil then
		v = createWeakSet({}) -- inferred equivalent call
		list[4] = v
	end
	return v
end

local function compactSource(list) -- 2 equivalent calls inferred from this helper
	local item = list[7]
	if item then
		return item
	end
	local function source(callback, flag: boolean?)
		if callback ~= nil then
			if flag then
				local item = list[4]
				if item then
					item[callback] = nil
				end
			else
				compactObservers(list)[callback] = true -- inferred equivalent call
			end
			return 0
		end
		return list[3]
	end

	list[7] = source
	return source
end

local function connectCompactToScope(list, callback)
	if callback then
		local result = callback(compactSource(list)) -- inferred equivalent call
		if result ~= nil then
			compactObservers(list)[result] = true -- inferred equivalent call
		end
	elseif callback == nil and warnScopelessReads and count > 0 then
		local info, line = debug.info(4, "sl")
		local text = `{tostring(info)}:{tostring(line)}`
		if set[text] == nil then
			set[text] = true
			fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
		end
	end
end

local function notifyCompactObservers(versions)
	local version = versions[4]
	local count = 0
	if version then
		for k in version do
			k()
			count += 1
		end
		table.clear(version)
	end
	if hasKey then
		fn3(count)
	end
end

local function createCompactSignal(value, callback, name: string?, p)
	local v = if showInternals then { name = name, version = 0, value = value } else nil
	local versions = {
		false,
		nil,
		0,
		nil,
		value,
		if callback ~= nil then callback else defaultEquals,
		nil,
		p,
		v,
	}

	local function getter(callback)
		ensureCompactInitialized(versions)

		if callback then
			local result = callback(compactSource(versions)) -- inferred equivalent call
			if result ~= nil then
				compactObservers(versions)[result] = true -- inferred equivalent call
			end
		elseif callback == nil and warnScopelessReads and count > 0 then
			local info, line = debug.info(4, "sl")
			local text = `{tostring(info)}:{tostring(line)}`
			if set[text] == nil then
				set[text] = true
				fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
			end
		end

		return versions[2]
	end

	local function setter(callback)
		ensureCompactInitialized(versions)
		local version = versions[2]
		local version2 = if typeof(callback) == "function" then callUserSpace(callback, version) else callback
		if not callUserSpace(versions[6], version, version2) then
			if hasKey then
				fn2()
			end
			versions[2] = version2
			versions[3] = os.clock()
			if v then
				v.version = versions[3]
				v.value = version2
			end
			notifyCompactObservers(versions)
			local version3 = versions[8]
			if version3 == nil or version3.flushOnSet ~= false then
				flush()
			end
		end
	end

	if v then
		object[getter] = v
	end
	return getter, setter
end

local function createComputed(callback, callback2, name: string?)
	local flag = false
	local flag2 = false
	local lastTime = 0
	local lastTime2 = 0

	local value
	local set2
	local weakSet

	local v = if callback2 ~= nil then callback2 else defaultEquals
	local v2 = if showInternals then { name = name, version = 0 } else nil

	local function notifyObservers()
		for k in weakSet do
			k()
		end
		table.clear(weakSet)
	end

	local function observer()
		if not flag2 then
			flag2 = true

			for k in weakSet do
				k()
			end
			table.clear(weakSet)
		end
	end

	local function scope(callback)
		set2[callback] = true
		return observer
	end

	local function evaluate()
		if not hasKey then
			return evaluateWithScope(callback, scope)
		end
		local result = fn4()
		local success, result2 = xpcall(function()
			return evaluateWithScope(callback, scope)
		end, debug.traceback)
		fn5(result)
		if not success then
			error(result2, 0)
		end
		return result2
	end

	local function ensureInitialized()
		if not flag then
			flag = true
			weakSet = createWeakSet({}) -- inferred equivalent call
			set2 = {}
			value = evaluate()
			lastTime2 = os.clock()
			lastTime = lastTime2
			if v2 then
				v2.version = lastTime2
				v2.value = value
			end
		end
	end

	local function disconnectSources()
		for k in set2 do
			k(observer, true)
		end
		table.clear(set2)
	end

	local function flushNotifications()
		if flag2 then
			flag2 = false
			for k in set2 do
				local result = k()
				if result > lastTime2 then
					for k2 in set2 do
						k2(observer, true)
					end
					table.clear(set2)

					local result2 = evaluate()
					lastTime2 = os.clock()
					if not callUserSpace(v, value, result2) then
						value = result2
						lastTime = lastTime2
						if v2 then
							v2.version = lastTime2
							v2.value = value
						end
					end
					return
				end
			end
			for k in set2 do
				k(observer)
			end
		end
	end

	local function source(callback, flag: boolean?)
		if callback ~= nil then
			if flag then
				weakSet[callback] = nil
			else
				weakSet[callback] = true
			end
			return 0
		end
		flushNotifications()
		return lastTime
	end

	local function connectToScope(callback)
		if callback then
			local result = callback(source)

			if result ~= nil then
				weakSet[result] = true
			end
		elseif callback == nil and warnScopelessReads and count > 0 then
			local info, line = debug.info(4, "sl")
			local text = `{tostring(info)}:{tostring(line)}`
			if set[text] == nil then
				set[text] = true
				fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
			end
		end
	end

	local function getter(callback)
		ensureInitialized()
		flushNotifications()

		if callback then
			local result = callback(source)

			if result ~= nil then
				weakSet[result] = true
			end
		elseif callback == nil and warnScopelessReads and count > 0 then
			local info, line = debug.info(4, "sl")
			local text = `{tostring(info)}:{tostring(line)}`
			if set[text] == nil then
				set[text] = true
				fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
			end
		end

		return value
	end

	if v2 then
		object[getter] = v2
	end
	return getter
end

local function addSourceToSlot(list, key: number, callback) -- 2 equivalent calls inferred from this helper
	local item = list[key]
	if item == nil then
		list[key] = callback
	elseif item ~= callback then
		if type(item) == "function" then
			list[key] = { [item] = true, [callback] = true }
		else
			item[callback] = true
		end
	end
end

local function disconnectSourceSlot(list, key: number, callback)
	local item = list[key]
	if item ~= nil then
		if type(item) == "function" then
			item(callback, true)
			list[key] = nil
		else
			for k in item do
				k(callback, true)
			end
			table.clear(item)
		end
	end
end

local function notifyCompactComputedObservers(list)
	local item = list[7]
	if item then
		for k in item do
			k()
		end
		table.clear(item)
	end
end

local function markCompactComputedStale(list)
	if not list[4] then
		list[4] = true
		local item = list[7]
		if item then
			for k in item do
				k()
			end
			table.clear(item)
		end
	end
end

local function evaluateCompactComputed(list)
	local v = list[9]
	if v == nil then
		local function fn9()
			if not list[4] then
				list[4] = true
				local item = list[7]
				if item then
					for k in item do
						k()
					end
					table.clear(item)
				end
			end
		end
		v = function(callback)
			addSourceToSlot(list, 6, callback) -- inferred equivalent call
			return fn9
		end
		list[8] = fn9
		list[9] = v
	end
	local item = list[5]
	if not hasKey then
		return evaluateWithScope(item, v)
	end
	local result = fn4()
	local success, result2 = xpcall(function()
		return evaluateWithScope(item, v)
	end, debug.traceback)
	fn5(result)
	if not success then
		error(result2, 0)
	end
	return result2
end

local function ensureCompactComputedInitialized(list)
	if list[1] < 0 then
		list[1] = 0
		local compactComputed = evaluateCompactComputed(list)
		local now = os.clock()
		list[2] = compactComputed
		list[1] = now
		list[3] = now
		local item = list[12]
		if item then
			item.version = now
			item.value = compactComputed
		end
	end
end

local function flushCompactComputed(list)
	if not list[4] then
		return
	end
	list[4] = false
	local item = list[6]
	local item2 = list[1]
	local flag = false
	if type(item) == "function" then
		flag = item() > item2
	elseif item ~= nil then
		for k in item do
			if k() > item2 then
				flag = true
				break
			end
		end
	end
	if flag then
		disconnectSourceSlot(list, 6, list[8])
		local compactComputed = evaluateCompactComputed(list)
		local now = os.clock()
		list[1] = now
		local item3 = list[11]
		local v
		if item3 == nil then
			v = list[2] == compactComputed
		else
			v = callUserSpace(item3, list[2], compactComputed)
		end
		if not v then
			list[2] = compactComputed
			list[3] = now
			local item4 = list[12]
			if item4 then
				item4.version = now
				item4.value = compactComputed
			end
		end
		return
	end
	local item3 = list[8]
	if type(item) == "function" then
		item(item3)
	elseif item ~= nil then
		for k in item do
			k(item3)
		end
	end
end

local function compactComputedObservers(list) -- 3 equivalent calls inferred from this helper
	local v = list[7]
	if v == nil then
		v = createWeakSet({}) -- inferred equivalent call
		list[7] = v
	end
	return v
end

local function compactComputedSource(list) -- 2 equivalent calls inferred from this helper
	local item = list[10]
	if item then
		return item
	end
	local function source(callback, flag: boolean?)
		if callback ~= nil then
			if flag then
				local item = list[7]
				if item then
					item[callback] = nil
				end
			else
				compactComputedObservers(list)[callback] = true -- inferred equivalent call
			end
			return 0
		end
		flushCompactComputed(list)
		return list[3]
	end

	list[10] = source
	return source
end

local function connectCompactComputedToScope(list, callback)
	if callback then
		local result = callback(compactComputedSource(list)) -- inferred equivalent call
		if result ~= nil then
			compactComputedObservers(list)[result] = true -- inferred equivalent call
		end
	elseif callback == nil and warnScopelessReads and count > 0 then
		local info, line = debug.info(4, "sl")
		local text = `{tostring(info)}:{tostring(line)}`
		if set[text] == nil then
			set[text] = true
			fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
		end
	end
end

local function createCompactComputed(callback, callback2, name: string?)
	local v = if showInternals then { name = name, version = 0 } else nil

	local list = if callback2 == nil and v == nil
		then { -1, nil, 0, false, callback, nil, nil, nil, nil, nil }
		else { -1, nil, 0, false, callback, nil, nil, nil, nil, nil, callback2, v }

	local function getter(callback)
		if list[1] < 0 then
			local list2 = list
			if list2[1] < 0 then
				list2[1] = 0
				local compactComputed = evaluateCompactComputed(list2)
				local now = os.clock()
				list2[2] = compactComputed
				list2[1] = now
				list2[3] = now
				local item = list2[12]
				if item then
					item.version = now
					item.value = compactComputed
				end
			end
		elseif list[4] then
			flushCompactComputed(list)
		end
		if callback then
			local result = callback(list[10] or compactComputedSource(list)) -- inferred equivalent call
			if result ~= nil then
				(list[7] or compactComputedObservers(list))[result] = true -- inferred equivalent call
			end
		elseif callback == nil and warnScopelessReads and count > 0 and warnScopelessReads and count > 0 then
			local info, line = debug.info(4, "sl")
			local text = `{tostring(info)}:{tostring(line)}`
			if set[text] == nil then
				set[text] = true
				fn(`Signals: a source was read without naming a scope at {text}, so nothing re-runs when it changes`)
			end
		end

		return list[2]
	end

	if v then
		object[getter] = v
	end
	return getter
end

local function createEffect(callback, callback2, p: string?)
	local flag = false
	local flag2 = false
	local flag3 = false
	local lastTime = 0
	local v

	local set = {}

	local observer

	local function runCleanup()
		if v then
			local callback = v
			v = nil

			local success, result = xpcall(callback, debug.traceback)
			if not success then
				warn(`Signals: effect cleanup errored{if p then ` in '{p}'` else ""}: {result}`)
			end
		end
	end

	local function disconnectSources()
		for k in set do
			k(observer, true)
		end
		table.clear(set)
	end

	local function dispose()
		flag3 = true

		if v then
			local callback = v
			v = nil

			local success, result = xpcall(callback, debug.traceback)
			if not success then
				warn(`Signals: effect cleanup errored{if p then ` in '{p}'` else ""}: {result}`)
			end
		end

		for k in set do
			k(observer, true)
		end
		table.clear(set)
	end

	local function scope(callback)
		set[callback] = true
		return observer
	end

	local function runEffect()
		if v then
			local callback3 = v
			v = nil

			local success, result = xpcall(callback3, debug.traceback)
			if not success then
				warn(`Signals: effect cleanup errored{if p then ` in '{p}'` else ""}: {result}`)
			end
		end

		local v2

		if hasKey then
			local result = fn6()
			local success, result2 = xpcall(function()
				return evaluateWithScope(callback, scope)
			end, debug.traceback)
			fn7(result, p)
			if not success then
				error(result2, 0)
			end
			v2 = result2
		else
			v2 = evaluateWithScope(callback, scope)
		end
		if SignalsEffectCleanup and typeof(v2) == "function" then
			v = v2
			if flag3 and v then
				local callback3 = v
				v = nil

				local success, result = xpcall(callback3, debug.traceback)
				if not success then
					warn(`Signals: effect cleanup errored{if p then ` in '{p}'` else ""}: {result}`)
				end
			end
		end
	end

	local processNotification

	local function enqueueExternal()
		local flag = false
		local success, result = xpcall(function()
			callback2(function()
				assert(flag, "Signals: scheduleWork must defer effect work")
				processNotification()
			end)
		end, debug.traceback)
		flag = true
		if not success then
			flag2 = false
			error(result, 0)
		end
	end

	function processNotification()
		if flag3 then
			return
		end
		flag2 = false

		if not flag then
			runEffect()
			lastTime = os.clock()
			flag = true
			return
		end
		for k in set do
			local result = k()
			if lastTime < result then
				for k2 in set do
					k2(observer, true)
				end
				table.clear(set)

				runEffect()
				lastTime = os.clock()
				return
			end
		end

		for k in set do
			k(observer)
		end
	end

	function observer()
		if not flag3 and not flag2 then
			flag2 = true
			if callback2 then
				local flag = false
				local success, result = xpcall(function()
					callback2(function()
						assert(flag, "Signals: scheduleWork must defer effect work")
						processNotification()
					end)
				end, debug.traceback)
				flag = true
				if not success then
					flag2 = false
					error(result, 0)
				end

				return
			end

			schedule(processNotification)
		end
	end

	if callback2 then
		flag2 = true
		local flag4 = false
		local success, result = xpcall(function()
			callback2(function()
				assert(flag4, "Signals: scheduleWork must defer effect work")
				processNotification()
			end)
		end, debug.traceback)
		flag4 = true
		if not success then
			flag2 = false
			error(result, 0)
		end
	else
		runEffect()
		lastTime = os.clock()
		flag = true
	end

	return dispose
end

local function runCompactCleanup(list)
	local callback = list[5]
	if callback then
		list[5] = nil
		local success, result = xpcall(callback, debug.traceback)
		if not success then
			local item = list[10]
			warn(`Signals: effect cleanup errored{if item then ` in '{item}'` else ""}: {result}`)
		end
	end
end

local function runCompactEffect(list)
	local callback = list[5]
	if callback then
		list[5] = nil
		local success, result = xpcall(callback, debug.traceback)
		if not success then
			local item = list[10]
			warn(`Signals: effect cleanup errored{if item then ` in '{item}'` else ""}: {result}`)
		end
	end

	local v = list[7]
	if v == nil then
		local item = list[6]
		v = function(callback)
			addSourceToSlot(list, 4, callback) -- inferred equivalent call
			return item
		end
		list[7] = v
	end
	local item = list[3]
	local v2

	if hasKey then
		local result = fn6()
		local success, result2 = xpcall(function()
			return evaluateWithScope(item, v)
		end, debug.traceback)
		fn7(result, list[10])
		if not success then
			error(result2, 0)
		end
		v2 = result2
	else
		v2 = evaluateWithScope(item, v)
	end
	if SignalsEffectCleanup and typeof(v2) == "function" then
		list[5] = v2
		if bit32.btest(list[2], 2) then
			local callback2 = list[5]
			if callback2 then
				list[5] = nil
				local success, result = xpcall(callback2, debug.traceback)
				if not success then
					local item2 = list[10]
					warn(`Signals: effect cleanup errored{if item2 then ` in '{item2}'` else ""}: {result}`)
				end
			end
		end
	end
end

local function processCompactEffect(list)
	if bit32.btest(list[2], 2) then
		return
	end
	list[2] = bit32.band(list[2], 0xFFFFFFFE)
	local item = list[1]
	if item < 0 then
		runCompactEffect(list)
		list[1] = os.clock()
		return
	end
	local item2 = list[4]
	local flag = false
	if type(item2) == "function" then
		flag = item2() > item
	elseif item2 ~= nil then
		for k in item2 do
			if k() > item then
				flag = true
				break
			end
		end
	end
	if flag then
		disconnectSourceSlot(list, 4, list[6])
		runCompactEffect(list)
		list[1] = os.clock()
		return
	end
	local item3 = list[6]
	if type(item2) == "function" then
		item2(item3)
	elseif item2 ~= nil then
		for k in item2 do
			k(item3)
		end
	end
end

local function enqueueCompactExternal(list)
	local flag = false
	local item = list[9]
	local success, result = xpcall(function()
		item(function()
			assert(flag, "Signals: scheduleWork must defer effect work")
			processCompactEffect(list)
		end)
	end, debug.traceback)
	flag = true
	if not success then
		list[2] = bit32.band(list[2], 0xFFFFFFFE)
		error(result, 0)
	end
end

local function notifyCompactEffect(list)
	local item = list[2]
	if item == 0 then
		list[2] = 1
		if list[9] then
			enqueueCompactExternal(list)
		else
			local v = list[8]
			if v == nil then
				v = function()
					processCompactEffect(list)
				end
				list[8] = v
			end
			schedule(v)
		end
	end
end

local function createCompactEffect(callback, callback2, p: string?)
	local list = if callback2 == nil and p == nil
		then { -1, 0, callback, nil, nil, nil, nil, nil }
		else { -1, 0, callback, nil, nil, nil, nil, nil, callback2, p }

	local function obs()
		notifyCompactEffect(list)
	end
	list[6] = obs

	local function dispose()
		list[2] = bit32.bor(list[2], 2)
		local list2 = list
		local callback = list2[5]
		if callback then
			list2[5] = nil
			local success, result = xpcall(callback, debug.traceback)
			if not success then
				local item = list2[10]
				warn(`Signals: effect cleanup errored{if item then ` in '{item}'` else ""}: {result}`)
			end
		end

		disconnectSourceSlot(list, 4, obs)
	end

	if callback2 then
		list[2] = 1
		enqueueCompactExternal(list)
	else
		runCompactEffect(list)
		list[1] = os.clock()
	end

	return dispose
end

return {
	createSignal = if SignalsCompactSignal then createCompactSignal else createSignal,
	createComputed = if SignalsCompactComputed then createCompactComputed else createComputed,

	createEffect = if SignalsCompactEffect then createCompactEffect else createEffect,

	configure = configure,
	getDebugState = getDebugState,
	setHooks = setHooks,
	isCallable = isCallable,
}