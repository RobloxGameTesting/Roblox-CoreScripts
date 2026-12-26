-- 10 of 10 functions are the same as in Shared 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local ReactElementType = require(script.Parent.ReactElementType)

local flowtypesroblox = require(script.Parent["flowtypes.roblox"])

local ReactSymbols = require(script.Parent.ReactSymbols)
local REACT_SUSPENSE_TYPE = ReactSymbols.REACT_SUSPENSE_TYPE
local REACT_SUSPENSE_LIST_TYPE = ReactSymbols.REACT_SUSPENSE_LIST_TYPE
local REACT_FORWARD_REF_TYPE = ReactSymbols.REACT_FORWARD_REF_TYPE
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE
local REACT_BLOCK_TYPE = ReactSymbols.REACT_BLOCK_TYPE
local REACT_LAZY_TYPE = ReactSymbols.REACT_LAZY_TYPE

local ConsolePatchingDev = require(script.Parent["ConsolePatchingDev.roblox"])
local disableLogs = ConsolePatchingDev.disableLogs
local reenableLogs = ConsolePatchingDev.reenableLogs

local ReactSharedInternals = require(script.Parent.ReactSharedInternals)
local ReactCurrentDispatcher = ReactSharedInternals.ReactCurrentDispatcher

local describeComponentFrame

local function describeOwner(owner)
	if type(owner) == "function" then
		return debug.info(owner, "n")
	elseif type(owner) == "table" then
		return tostring(owner)
	end
	return nil
end

local function describeBuiltInComponentFrame(name: string, source, owner)
	local ownerName
	if ReactGlobals.__DEV__ and owner then
		if type(owner) == "function" then
			ownerName = debug.info(owner, "n")
		elseif type(owner) == "table" then
			ownerName = tostring(owner)
		else
			ownerName = nil
		end
	end

	return describeComponentFrame(name, source, ownerName)
end

local reentry = false
local componentFrameCache
if ReactGlobals.__DEV__ then
	componentFrameCache = setmetatable({}, { __mode = "k" })
end
local function describeNativeComponentFrame(fn, construct: boolean)
	if not fn or reentry then
		return ""
	end

	if ReactGlobals.__DEV__ then
		local frame = componentFrameCache[fn]

		if frame ~= nil then
			return frame
		end
	end

	local control
	reentry = true

	local previousDispatcher

	if ReactGlobals.__DEV__ then
		previousDispatcher = ReactCurrentDispatcher.current

		ReactCurrentDispatcher.current = nil
		disableLogs()
	end

	local traceback
	local _, sample = xpcall(function()
		if construct then return end

		local _, x = pcall(function()
			traceback = debug.traceback()
			error({ stack = traceback })
		end)
		control = x

		fn()
	end, function(message)
		return {
			message = message,
			stack = traceback,
		}
	end)

	local earlyOutValue

	if sample and control and type(sample.stack) == "string" then
		local sampleLines = string.split(sample.stack, "\n")
		local controlLines = string.split(control.stack, "\n")

		local sampleIndex = #sampleLines - 1
		local controlIndex = #controlLines - 1

		while sampleIndex >= 2 and controlIndex >= 0 and sampleLines[sampleIndex] ~= controlLines[controlIndex] do
			controlIndex -= 1
		end

		while sampleIndex >= 3 and controlIndex >= 1 do
			sampleIndex -= 1
			controlIndex -= 1

			if sampleLines[sampleIndex] ~= controlLines[controlIndex] then
				if sampleIndex == 1 and controlIndex == 1 then
					break
				end
				repeat
					sampleIndex -= 1
					controlIndex -= 1

					if controlIndex < 0 or sampleLines[sampleIndex] ~= controlLines[controlIndex] then
						local frame = "\n" .. "    in " .. sampleLines[sampleIndex]

						if ReactGlobals.__DEV__ then
							componentFrameCache[fn] = frame
						end

						earlyOutValue = frame
					end
				until not (sampleIndex >= 3 and controlIndex >= 1)

				break
			end
		end
	end

	reentry = false
	if ReactGlobals.__DEV__ then
		ReactCurrentDispatcher.current = previousDispatcher
		reenableLogs()
	end

	if earlyOutValue ~= nil then
		return earlyOutValue
	end

	local name
	if type(fn) == "function" then
		name = debug.info(fn, "n")
	elseif type(fn) == "table" then
		name = tostring(fn)
	else
		name = ""
	end

	local syntheticFrame = ""
	if name ~= nil and name ~= "" then
		local ___DEV__ = ReactGlobals.__DEV__

		syntheticFrame = describeComponentFrame(name, nil, nil)
	end

	if ReactGlobals.__DEV__ then
		componentFrameCache[fn] = syntheticFrame
	end

	return syntheticFrame
end

function describeComponentFrame(name: string?, source, ownerName: string?)
	local sourceInfo = ""

	if ReactGlobals.__DEV__ and source then
		local path = source.fileName
		local fileName = string.gsub(path, "^(.*)[\\/]", "")

		if string.match(fileName, "^init%.") then
			local pathBeforeSlash = string.match(path, "^(.*)[\\/]")

			if pathBeforeSlash and #pathBeforeSlash ~= 0 then
				local folderName = string.gsub(pathBeforeSlash, "^(.*)[\\/]", "")
				fileName = folderName .. "/" .. fileName
			end
		end

		sourceInfo = " (at " .. fileName .. ":" .. source.lineNumber .. ")"
	elseif ownerName then
		sourceInfo = " (created by " .. ownerName .. ")"
	end

	return "\n    in " .. (name or "Unknown") .. sourceInfo
end

local function describeClassComponentFrame(ctor, source, owner)
	local name = tostring(ctor)
	local ownerName
	if ReactGlobals.__DEV__ and owner then
		if type(owner) == "function" then
			ownerName = debug.info(owner, "n")
		elseif type(owner) == "table" then
			ownerName = tostring(owner)
		else
			ownerName = nil
		end
	end

	return describeComponentFrame(name, source, ownerName)
end

local function describeFunctionComponentFrame(fn, source, ownerFn)
	if not fn then
		return ""
	end

	local name = if type(fn) == "function" then debug.info(fn, "n") else tostring(fn)
	local ownerName
	if ReactGlobals.__DEV__ and ownerFn then
		if type(ownerFn) == "function" then
			ownerName = debug.info(ownerFn, "n")
		elseif type(ownerFn) == "table" then
			ownerName = tostring(ownerFn)
		else
			ownerName = nil
		end
	end

	return describeComponentFrame(name, source, ownerName)
end

local function describeUnknownElementTypeFrameInDEV(type_, source, ownerFn)
	if not ReactGlobals.__DEV__ then
		return ""
	end
	if type_ == nil then
		return ""
	end

	if type(type_) == "table" and type(type_.__ctor) == "function" then
		return describeClassComponentFrame(type_, source, ownerFn)
	end

	if type(type_) == "function" then
		return describeFunctionComponentFrame(type_, source, ownerFn)
	end

	if type(type_) == "string" then
		return describeBuiltInComponentFrame(type_, source, ownerFn)
	end

	if type_ == REACT_SUSPENSE_TYPE then
		return describeBuiltInComponentFrame("Suspense", source, ownerFn)
	elseif type_ == REACT_SUSPENSE_LIST_TYPE then
		return describeBuiltInComponentFrame("SuspenseList", source, ownerFn)
	end

	if type(type_) == "table" then
		local typeProp = type_["$$typeof"]
		if typeProp == REACT_FORWARD_REF_TYPE then
			return describeFunctionComponentFrame(type_.render, source, ownerFn)
		elseif typeProp == REACT_MEMO_TYPE then
			return describeUnknownElementTypeFrameInDEV(type_.type, source, ownerFn)
		elseif typeProp == REACT_BLOCK_TYPE then
			return describeFunctionComponentFrame(type_._render, source, ownerFn)
		elseif typeProp == REACT_LAZY_TYPE then
			local payload = type_._payload
			local init = type_._init

			local ok, result = pcall(function()
				describeUnknownElementTypeFrameInDEV(
					init(payload),
					source,
					ownerFn
				)
			end)

			if ok then
				return result
			end
		end
	end

	return ""
end

return {
	describeComponentFrame = describeComponentFrame,
	describeBuiltInComponentFrame = describeBuiltInComponentFrame,
	describeNativeComponentFrame = describeNativeComponentFrame,
	describeClassComponentFrame = describeClassComponentFrame,
	describeFunctionComponentFrame = describeFunctionComponentFrame,
	describeUnknownElementTypeFrameInDEV = describeUnknownElementTypeFrameInDEV,
}