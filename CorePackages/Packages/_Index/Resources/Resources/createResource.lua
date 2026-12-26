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

local function disposeChildren(list)
	local list2 = {}

	for i = #list, 1, -1 do
		local callback = list[i]
		local success, result = pcall(callback)
		if not success then
			table.insert(list2, result)
		end
	end

	if #list2 > 0 then
		error(table.concat(list2, "\n"))
	end
end

local function createResource(callback)
	local flag = false

	local list = {}

	local function dispose() -- 1 equivalent call inferred from this helper
		if not flag then
			flag = true
			local list2 = list
			list = {}
			disposeChildren(list2)
		end
	end

	local function capture(p) -- 1 equivalent call inferred from this helper
		if flag then
			error("attempted to track a child after the resource has been disposed")
		else
			table.insert(list, p)
		end
	end

	local function own(p, ...)
		capture(p) -- inferred equivalent call
		return ...
	end

	local function handleError(success: boolean, ...)
		if not success then
			dispose() -- inferred equivalent call
			error((select(1, ...)))
		end
		return ...
	end

	return once(dispose), handleError(pcall(callback, own)) -- inferred equivalent call
end

return createResource