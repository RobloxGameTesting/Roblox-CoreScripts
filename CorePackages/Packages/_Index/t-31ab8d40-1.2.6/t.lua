-- 46 of 46 functions are the same as in t 1.2.6 (osyrisrblx/t, MIT) and take their names from there

local typeof = typeof or type

local function primitive(typeName) -- 36 equivalent calls inferred from this helper
	return function(value)
		local valueType = typeof(value)
		if valueType == typeName then
			return true
		end
		return false, string.format("%s expected, got %s", typeName, valueType)
	end
end

local t = {}

function t.any(value)
	if value ~= nil then
		return true
	end
	return false, "any expected, got nil"
end

t.boolean = primitive("boolean") -- inferred equivalent call

t.thread = primitive("thread") -- inferred equivalent call

t.callback = primitive("function") -- inferred equivalent call

t.none = primitive("nil") -- inferred equivalent call

t.string = primitive("string") -- inferred equivalent call

t.table = primitive("table") -- inferred equivalent call

t.userdata = primitive("userdata") -- inferred equivalent call

function t.number(value)
	local valueType = typeof(value)
	if valueType == "number" then
		if value == value then
			return true
		end
		return false, "unexpected NaN value"
	end

	return false, string.format("number expected, got %s", valueType)
end

function t.nan(value)
	if value ~= value then
		return true
	end
	return false, "unexpected non-NaN value"
end

t.Axes = primitive("Axes") -- inferred equivalent call

t.BrickColor = primitive("BrickColor") -- inferred equivalent call

t.CFrame = primitive("CFrame") -- inferred equivalent call

t.Color3 = primitive("Color3") -- inferred equivalent call

t.ColorSequence = primitive("ColorSequence") -- inferred equivalent call

t.ColorSequenceKeypoint = primitive("ColorSequenceKeypoint") -- inferred equivalent call

t.DockWidgetPluginGuiInfo = primitive("DockWidgetPluginGuiInfo") -- inferred equivalent call

t.Faces = primitive("Faces") -- inferred equivalent call

t.Instance = primitive("Instance") -- inferred equivalent call

t.NumberRange = primitive("NumberRange") -- inferred equivalent call

t.NumberSequence = primitive("NumberSequence") -- inferred equivalent call

t.NumberSequenceKeypoint = primitive("NumberSequenceKeypoint") -- inferred equivalent call

t.PathWaypoint = primitive("PathWaypoint") -- inferred equivalent call

t.PhysicalProperties = primitive("PhysicalProperties") -- inferred equivalent call

t.Random = primitive("Random") -- inferred equivalent call

t.Ray = primitive("Ray") -- inferred equivalent call

t.Rect = primitive("Rect") -- inferred equivalent call

t.Region3 = primitive("Region3") -- inferred equivalent call

t.Region3int16 = primitive("Region3int16") -- inferred equivalent call

t.TweenInfo = primitive("TweenInfo") -- inferred equivalent call

t.UDim = primitive("UDim") -- inferred equivalent call

t.UDim2 = primitive("UDim2") -- inferred equivalent call

t.Vector2 = primitive("Vector2") -- inferred equivalent call

t.Vector3 = primitive("Vector3") -- inferred equivalent call

t.Vector3int16 = primitive("Vector3int16") -- inferred equivalent call

t.Enum = primitive("Enum") -- inferred equivalent call

t.EnumItem = primitive("EnumItem") -- inferred equivalent call

t.RBXScriptSignal = primitive("RBXScriptSignal") -- inferred equivalent call

t.RBXScriptConnection = primitive("RBXScriptConnection") -- inferred equivalent call

function t.literal(...)
	local size = select("#", ...)
	if size == 1 then
		local literal = ...
		return function(value)
			if value ~= literal then
				return false, string.format("expected %s, got %s", tostring(literal), tostring(value))
			end
			return true
		end
	end
	local literals = {}
	for i = 1, size do
		local value = select(i, ...)
		literals[i] = t.literal(value)
	end
	return t.union(unpack(literals))
end

t.exactly = t.literal

function t.keyOf(keyTable)
	local keys = {}
	for key in pairs(keyTable) do
		keys[#keys + 1] = key
	end
	return t.literal(unpack(keys))
end

function t.valueOf(valueTable)
	local values = {}
	for _, value in pairs(valueTable) do
		values[#values + 1] = value
	end
	return t.literal(unpack(values))
end

function t.integer(value)
	local success, errMsg = t.number(value)
	if not success then
		return false, errMsg or ""
	end
	if value % 1 == 0 then
		return true
	end
	return false, string.format("integer expected, got %s", value)
end

function t.numberMin(min)
	return function(value)
		local success, errMsg = t.number(value)
		if not success then
			return false, errMsg or ""
		end
		if value >= min then
			return true
		end
		return false, string.format("number >= %s expected, got %s", min, value)
	end
end

function t.numberMax(max)
	return function(value)
		local success, errMsg = t.number(value)
		if not success then
			return false, errMsg
		end
		if value <= max then
			return true
		end
		return false, string.format("number <= %s expected, got %s", max, value)
	end
end

function t.numberMinExclusive(min)
	return function(value)
		local success, errMsg = t.number(value)
		if not success then
			return false, errMsg or ""
		end
		if value > min then
			return true
		end
		return false, string.format("number > %s expected, got %s", min, value)
	end
end

function t.numberMaxExclusive(max)
	return function(value)
		local success, errMsg = t.number(value)
		if not success then
			return false, errMsg or ""
		end
		if value < max then
			return true
		end
		return false, string.format("number < %s expected, got %s", max, value)
	end
end

t.numberPositive = t.numberMinExclusive(0)

t.numberNegative = t.numberMaxExclusive(0)

function t.numberConstrained(min, max)
	assert(t.number(min) and t.number(max))
	local minCheck = t.numberMin(min)
	local maxCheck = t.numberMax(max)
	return function(value)
		local success, result = minCheck(value)
		if not success then
			return false, result or ""
		end

		local success2, result2 = maxCheck(value)
		if not success2 then
			return false, result2 or ""
		end

		return true
	end
end

function t.numberConstrainedExclusive(min, max)
	assert(t.number(min) and t.number(max))
	local minCheck = t.numberMinExclusive(min)
	local maxCheck = t.numberMaxExclusive(max)
	return function(value)
		local success, result = minCheck(value)
		if not success then
			return false, result or ""
		end

		local success2, result2 = maxCheck(value)
		if not success2 then
			return false, result2 or ""
		end

		return true
	end
end

function t.match(pattern)
	assert(t.string(pattern))
	return function(value)
		local stringSuccess, stringErrMsg = t.string(value)
		if not stringSuccess then
			return false, stringErrMsg
		end

		if string.match(value, pattern) == nil then
			return false, string.format('"%s" failed to match pattern "%s"', value, pattern)
		end

		return true
	end
end

function t.optional(check)
	assert(t.callback(check))
	return function(value)
		if value == nil then
			return true
		end
		local success, errMsg = check(value)
		if success then
			return true
		end
		return false, string.format("(optional) %s", errMsg or "")
	end
end

function t.tuple(...)
	local checks = { ... }
	return function(...)
		local args = { ... }
		for i = 1, #checks do
			local success, errMsg = checks[i](args[i])
			if success == false then
				return false, string.format("Bad tuple index #%s:\n\t%s", i, errMsg or "")
			end
		end
		return true
	end
end

function t.keys(check)
	assert(t.callback(check))
	return function(value)
		local tableSuccess, tableErrMsg = t.table(value)
		if tableSuccess == false then
			return false, tableErrMsg or ""
		end

		for key in pairs(value) do
			local success, errMsg = check(key)
			if success == false then
				return false, string.format("bad key %s:\n\t%s", tostring(key), errMsg or "")
			end
		end

		return true
	end
end

function t.values(check)
	assert(t.callback(check))
	return function(value)
		local tableSuccess, tableErrMsg = t.table(value)
		if tableSuccess == false then
			return false, tableErrMsg or ""
		end

		for key, val in pairs(value) do
			local success, errMsg = check(val)
			if success == false then
				return false, string.format("bad value for key %s:\n\t%s", tostring(key), errMsg or "")
			end
		end

		return true
	end
end

function t.map(keyCheck, valueCheck)
	assert(t.callback(keyCheck), t.callback(valueCheck))
	local keyChecker = t.keys(keyCheck)
	local valueChecker = t.values(valueCheck)
	return function(value)
		local success, result = keyChecker(value)
		if not success then
			return false, result or ""
		end

		local success2, result2 = valueChecker(value)
		if not success2 then
			return false, result2 or ""
		end

		return true
	end
end

local arrayKeysCheck = t.keys(t.integer)

function t.array(check)
	assert(t.callback(check))
	local valuesCheck = t.values(check)
	return function(value)
		local keySuccess, keyErrMsg = arrayKeysCheck(value)
		if keySuccess == false then
			return false, string.format("[array] %s", keyErrMsg or "")
		end

		local arraySize = 0

		for _, _ in ipairs(value) do
			arraySize += 1
		end

		for key in pairs(value) do
			if key < 1 or key > arraySize then
				return false, string.format("[array] key %s must be sequential", tostring(key))
			end
		end

		local valueSuccess, valueErrMsg = valuesCheck(value)
		if not valueSuccess then
			return false, string.format("[array] %s", valueErrMsg or "")
		end

		return true
	end
end

local callbackArray = t.array(t.callback)

function t.union(...)
	local checks = { ... }
	assert(callbackArray(checks))
	return function(value)
		for _, check in pairs(checks) do
			if check(value) then
				return true
			end
		end
		return false, "bad type for union"
	end
end

t.some = t.union

function t.intersection(...)
	local checks = { ... }
	assert(callbackArray(checks))
	return function(value)
		for _, check in pairs(checks) do
			local success, errMsg = check(value)
			if not success then
				return false, errMsg or ""
			end
		end
		return true
	end
end

t.every = t.intersection

local checkInterface = t.map(t.any, t.callback)

function t.interface(checkTable)
	assert(checkInterface(checkTable))
	return function(value)
		local tableSuccess, tableErrMsg = t.table(value)
		if tableSuccess == false then
			return false, tableErrMsg or ""
		end

		for key, check in pairs(checkTable) do
			local success, errMsg = check(value[key])
			if success == false then
				return false, string.format("[interface] bad value for %s:\n\t%s", tostring(key), errMsg or "")
			end
		end
		return true
	end
end

function t.strictInterface(checkTable)
	assert(checkInterface(checkTable))
	return function(value)
		local tableSuccess, tableErrMsg = t.table(value)
		if tableSuccess == false then
			return false, tableErrMsg or ""
		end

		for key, check in pairs(checkTable) do
			local success, errMsg = check(value[key])
			if success == false then
				return false, string.format("[interface] bad value for %s:\n\t%s", tostring(key), errMsg or "")
			end
		end

		for key in pairs(value) do
			if not checkTable[key] then
				return false, string.format("[interface] unexpected field '%s'", tostring(key))
			end
		end

		return true
	end
end

function t.instanceOf(className, childTable)
	assert(t.string(className))

	local childrenCheck
	if childTable ~= nil then
		childrenCheck = t.children(childTable)
	end

	return function(value)
		local instanceSuccess, instanceErrMsg = t.Instance(value)
		if not instanceSuccess then
			return false, instanceErrMsg or ""
		end

		if value.ClassName ~= className then
			return false, string.format("%s expected, got %s", className, value.ClassName)
		end

		if childrenCheck then
			local childrenSuccess, childrenErrMsg = childrenCheck(value)
			if not childrenSuccess then
				return false, childrenErrMsg
			end
		end

		return true
	end
end
t.instance = t.instanceOf

function t.instanceIsA(className, childTable)
	assert(t.string(className))

	local childrenCheck
	if childTable ~= nil then
		childrenCheck = t.children(childTable)
	end

	return function(value)
		local instanceSuccess, instanceErrMsg = t.Instance(value)
		if not instanceSuccess then
			return false, instanceErrMsg or ""
		end

		if not value:IsA(className) then
			return false, string.format("%s expected, got %s", className, value.ClassName)
		end

		if childrenCheck then
			local childrenSuccess, childrenErrMsg = childrenCheck(value)
			if not childrenSuccess then
				return false, childrenErrMsg
			end
		end

		return true
	end
end

function t.enum(enum)
	assert(t.Enum(enum))
	return function(value)
		local enumItemSuccess, enumItemErrMsg = t.EnumItem(value)
		if not enumItemSuccess then
			return false, enumItemErrMsg
		end

		if value.EnumType == enum then
			return true
		end
		return false, string.format("enum of %s expected, got enum of %s", tostring(enum), tostring(value.EnumType))
	end
end

local checkWrap = t.tuple(t.callback, t.callback)

function t.wrap(callback, checkArgs)
	assert(checkWrap(callback, checkArgs))
	return function(...)
		assert(checkArgs(...))
		return callback(...)
	end
end

function t.strict(callback)
	return function(...)
		assert(callback(...))
	end
end

local checkChildren = t.map(t.string, t.callback)

function t.children(checkTable)
	assert(checkChildren(checkTable))

	return function(value)
		local instanceSuccess, instanceErrMsg = t.Instance(value)
		if not instanceSuccess then
			return false, instanceErrMsg or ""
		end

		local childrenByName = {}
		for _, child in pairs(value:GetChildren()) do
			local name = child.Name
			if checkTable[name] then
				if childrenByName[name] then
					return false, string.format('Cannot process multiple children with the same name "%s"', name)
				end
				childrenByName[name] = child
			end
		end

		for name, check in pairs(checkTable) do
			local success, errMsg = check(childrenByName[name])
			if not success then
				return false, string.format("[%s.%s] %s", value:GetFullName(), name, errMsg or "")
			end
		end

		return true
	end
end

return t