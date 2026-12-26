-- 2 of 3 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local ReactGlobals = require(parent.ReactGlobals)

local console = require(script.Parent.console)

local ReactSymbols = require(script.Parent.ReactSymbols)
local REACT_CONTEXT_TYPE = ReactSymbols.REACT_CONTEXT_TYPE
local REACT_FORWARD_REF_TYPE = ReactSymbols.REACT_FORWARD_REF_TYPE
local REACT_FRAGMENT_TYPE = ReactSymbols.REACT_FRAGMENT_TYPE
local REACT_PORTAL_TYPE = ReactSymbols.REACT_PORTAL_TYPE
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE
local REACT_PROFILER_TYPE = ReactSymbols.REACT_PROFILER_TYPE
local REACT_PROVIDER_TYPE = ReactSymbols.REACT_PROVIDER_TYPE
local REACT_STRICT_MODE_TYPE = ReactSymbols.REACT_STRICT_MODE_TYPE
local REACT_SUSPENSE_TYPE = ReactSymbols.REACT_SUSPENSE_TYPE
local REACT_SUSPENSE_LIST_TYPE = ReactSymbols.REACT_SUSPENSE_LIST_TYPE
local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE
local REACT_BLOCK_TYPE = ReactSymbols.REACT_BLOCK_TYPE
local ReactTypes = require(script.Parent.ReactTypes)

local describeError = require(script.Parent["ErrorHandling.roblox"]).describeError

local function getWrappedName(outerType, innerType, wrapperName: string)
	local functionName = "<function>"
	if typeof(innerType) == "table" then
		functionName = innerType.displayName or innerType.name or ""
	end
	return outerType.displayName
		or functionName ~= "" and string.format("%s(%s)", wrapperName, functionName)
		or wrapperName
end

local function getContextName(p) -- 2 equivalent calls inferred from this helper
	return p.displayName or "Context"
end

local function getComponentName(type)
	if type == nil then
		return nil
	end
	local typeofType = typeof(type)

	if ReactGlobals.__DEV__ and typeofType == "table" and typeof(type.tag) == "number" then
		console.warn(
			"Received an unexpected object in getComponentName(). This is likely a bug in React. Please file an issue."
		)
	end

	if typeofType == "function" then
		local name = debug.info(type, "n")

		if name and string.len(name) > 0 then
			return name
		end
		local fileName, line = debug.info(type, "sl")
		return string.format("%s:%d", fileName, line)
	end

	if typeofType == "string" then
		return type
	end

	if type == REACT_FRAGMENT_TYPE then
		return "Fragment"
	elseif type == REACT_PORTAL_TYPE then
		return "Portal"
	elseif type == REACT_PROFILER_TYPE then
		return "Profiler"
	elseif type == REACT_STRICT_MODE_TYPE then
		return "StrictMode"
	elseif type == REACT_SUSPENSE_TYPE then
		return "Suspense"
	elseif type == REACT_SUSPENSE_LIST_TYPE then
		return "SuspenseList"
	elseif typeofType == "table" then
		local typeProp = type["$$typeof"]
		if typeProp == REACT_CONTEXT_TYPE then
			return getContextName(type) .. ".Consumer" -- inferred equivalent call
		elseif typeProp == REACT_PROVIDER_TYPE then
			return getContextName(type._context) .. ".Provider" -- inferred equivalent call
		elseif typeProp == REACT_FORWARD_REF_TYPE then
			local innerType = type.render
			local functionName = "<function>"
			if typeof(innerType) == "table" then
				functionName = innerType.displayName or innerType.name or ""
			end
			return type.displayName
				or functionName ~= "" and string.format("%s(%s)", "ForwardRef", functionName)
				or "ForwardRef"
		elseif typeProp == REACT_MEMO_TYPE then
			return getComponentName(type.type)
		elseif typeProp == REACT_BLOCK_TYPE then
			return getComponentName(type._render)
		elseif typeProp == REACT_LAZY_TYPE then
			local payload = type._payload
			local init = type._init

			local ok, result = xpcall(init, describeError, payload)
			if ok then
				return getComponentName(result)
			end
			return nil
		end

		if type.displayName then
			return type.displayName
		end
		if type.name then
			return type.name
		end

		local mt = getmetatable(type)
		if mt and rawget(mt, "__tostring") then
			return tostring(type)
		end
	end

	return nil
end

return getComponentName