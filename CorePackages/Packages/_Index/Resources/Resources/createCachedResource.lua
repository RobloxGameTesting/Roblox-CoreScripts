local types = require(script.Parent.types)

local function once(callback) -- 1 equivalent call inferred from this helper
	local flag = false
	local function notAgain()
		if not flag then
			flag = true
			callback()
		end
	end
	return notAgain
end

local function createCachedResource(callback)
	local v
	local v2
	local count = 0

	local function disposeResource() -- 1 equivalent call inferred from this helper
		count -= 1
		if count == 0 then
			v = nil
			if v2 ~= nil then
				local fn = v2
				v2 = nil
				fn()
			end
		end
	end

	local function constructResource()
		v2, v = callback()
	end

	local function handleError(success: boolean, ...)
		if not success then
			disposeResource() -- inferred equivalent call
			error(...)
		end
	end

	local function cachedResource()
		count += 1
		if count == 1 then
			handleError(pcall(constructResource))
		end

		return once(disposeResource), v -- inferred equivalent call
	end

	return cachedResource
end

return createCachedResource