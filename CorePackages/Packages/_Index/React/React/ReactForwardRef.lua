-- 4 of 4 functions are the same as in React 17.3.14 (Roblox/react-luau, MIT) and take their names from there

local Packages = script.Parent.Parent
local ReactGlobals = require(Packages.ReactGlobals)

local console = require(Packages.Shared).console

local ReactSymbols = require(Packages.Shared).ReactSymbols
local ReactTypes = require(Packages.Shared)

local REACT_FORWARD_REF_TYPE = ReactSymbols.REACT_FORWARD_REF_TYPE
local REACT_MEMO_TYPE = ReactSymbols.REACT_MEMO_TYPE

local exports = {}

function exports.forwardRef(render)
	if ReactGlobals.__DEV__ then
		if typeof(render) == "table" and render["$$typeof"] == REACT_MEMO_TYPE then
			console.error(
				"forwardRef requires a render function but received a `memo` component. Instead of forwardRef(memo(...)), use memo(forwardRef(...))."
			)
		elseif typeof(render) ~= "function" then
			console.error(
				"forwardRef requires a render function but was given %s.",
				typeof(render)
			)
		else
			local argumentCount = debug.info(render, "a")
			if argumentCount ~= 0 and argumentCount ~= 2 then
				console.error(
					"forwardRef render functions accept exactly two parameters: props and ref. %s",
					argumentCount == 1 and "Did you forget to use the ref parameter?"
						or "Any additional parameter will be undefined."
				)
			end
		end
	end

	local elementType = {
		["$$typeof"] = REACT_FORWARD_REF_TYPE,
		render = render,
	}
	if ReactGlobals.__DEV__ then
		local ownName

		setmetatable(elementType, {
			__index = function(self, key)
				if key == "displayName" then
					return ownName
				end
				return rawget(self, key)
			end,
			__newindex = function(self, key, value)
				if key == "displayName" then
					ownName = value
				else
					rawset(self, key, value)
				end
			end,
		})
	end

	return elementType
end

return exports